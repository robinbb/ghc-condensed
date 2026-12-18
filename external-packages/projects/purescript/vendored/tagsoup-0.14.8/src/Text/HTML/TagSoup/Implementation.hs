{-# LANGUAGE RecordWildCards, PatternGuards #-}

module Text.HTML.TagSoup.Implementation where

import Data.List (concatMap, drop, filter, null, reverse, (++))
import Data.Maybe (Maybe(Just, Nothing))
import Data.Tuple (fst)
import Data.Bool (Bool(False, True), not, otherwise, (||))
import Data.Char (Char)
import Data.Function (id, ($), (.))
import Data.Eq (Eq((==)))
import Data.Bounded (Bounded(maxBound, minBound))
import Data.String (String)
import Text.Read (read)
import Text.Show (Show(show))
import Prelude (Integral(toInteger), Num(fromInteger), seq, maybe)
import Prelude (error)

import Text.HTML.TagSoup.Type
import Text.HTML.TagSoup.Options
import Text.StringLike as Str
import Numeric (readHex)
import Data.Char (chr, ord)
import Data.Ix
import Control.Exception(assert)
import Control.Arrow
import qualified Data.List.NonEmpty as NE

---------------------------------------------------------------------
-- BOTTOM LAYER

data Out
    = Char Char
    | Tag             -- <
    | TagShut         -- </
    | AttName
    | AttVal
    | TagEnd          -- >
    | TagEndClose     -- />
    | Comment         -- <!--
    | CommentEnd      -- -->
    | EntityName      -- &
    | EntityNum       -- &#
    | EntityHex       -- &#x
    | EntityEnd Bool  -- Attributed followed by ; for True, missing ; for False
    | Warn String
    | Pos Position
      deriving (Show,Eq)

errSeen x = Warn $ "Unexpected " ++ show x
errWant x = Warn $ "Expected " ++ show x

data S = S
    {s :: S
    ,tl :: S
    ,hd :: Char
    ,eof :: Bool
    ,next :: String -> Maybe S
    ,pos :: [Out] -> [Out]
    }


expand :: Position -> String -> S
expand p text = p `seq` res
    where res = S{s = res
                 ,tl = expand (positionChar p (maybe (error "head: empty list") NE.head (NE.nonEmpty text))) (maybe (error "tail: empty list") NE.tail (NE.nonEmpty text))
                 ,hd = if null text then '\0' else maybe (error "head: empty list") NE.head (NE.nonEmpty text)
                 ,eof = null text
                 ,next = next p text
                 ,pos = (Pos p:)
                 }

          next p' (t:ext) (s:tr) | t == s = next (positionChar p' t) ext tr
          next p'' text' [] = Just $ expand p'' text'
          next _ _ _ = Nothing


infixr &

class Outable a where (&) :: a -> [Out] -> [Out]
instance Outable Char where (&) = ampChar
instance Outable Out where (&) = ampOut
ampChar x y = Char x : y
ampOut x y = x : y


state :: String -> S
state s = expand nullPosition s

---------------------------------------------------------------------
-- TOP LAYER


output :: forall str . StringLike str => ParseOptions str -> [Out] -> [Tag str]
output ParseOptions{..} x = (if optTagTextMerge then tagTextMerge else id) $ go ((nullPosition,[]),x)
    where
        -- main choice loop
        go :: ((Position,[Tag str]),[Out]) -> [Tag str]
        go ((p,_),_) | p `seq` False = [] -- otherwise p is a space leak when optTagPosition == False
        go ((p,ws),xs) | not $ null ws = (if optTagWarning then (reverse ws++) else id) $ go ((p,[]),xs)
        go ((_,ws),Pos p2:xs) = go ((p2,ws),xs)

        go x' | isChar x' = pos x' $ TagText a : go y
            where (y,a) = charsStr x'
        go x'' | isTag x'' = pos x'' $ TagOpen a b : (if isTagEndClose z then pos x'' $ TagClose a : go (next z) else go (skip isTagEnd z))
            where (y,a) = charsStr $ next x''
                  (z,b) = atts y
        go x1 | isTagShut x1 = pos x1 $ (TagClose a:) $
                (if not (null b) then warn x1 "Unexpected attributes in close tag" else id) $
                if isTagEndClose z then warn x1 "Unexpected self-closing in close tag" $ go (next z) else go (skip isTagEnd z)
            where (y,a) = charsStr $ next x1
                  (z,b) = atts y
        go x2 | isComment x2 = pos x2 $ TagComment a : go (skip isCommentEnd y)
            where (y,a) = charsStr $ next x2
        go x3 | isEntityName x3 = poss x3 ((if optTagWarning then id else filter (not . isTagWarning)) $ optEntityData (a, getEntityEnd y)) ++ go (skip isEntityEnd y) 
            where (y,a) = charsStr $ next x3
        go x4 | isEntityNumHex x4 = pos x4 $ TagText (fromChar $ entityChr x4 a) : go (skip isEntityEnd y)
            where (y,a) = chars $ next x4
        go x5 | Just a <- fromWarn x5 = if optTagWarning then pos x5 $ TagWarning (fromString a) : go (next x5) else go (next x5)
        go x6 | isEof x6 = []
        go _ = error "go: unexpected argument"

        atts :: ((Position,[Tag str]),[Out]) -> ( ((Position,[Tag str]),[Out]) , [(str,str)] )
        atts x7 | isAttName x7 = second ((a,b):) $ atts z
            where (y,a) = charsStr (next x7)
                  (z,b) = if isAttVal y then charsEntsStr (next y) else (y, empty)
        atts x8 | isAttVal x8 = second ((empty,a):) $ atts y
            where (y,a) = charsEntsStr (next x8)
        atts x9 = (x9, [])

        -- chars
        chars x10 = charss False x10
        charsStr, charsEntsStr :: ((Position,[Tag str]),[Out]) -> ( ((Position,[Tag str]),[Out]) , str)
        charsStr x11 = (id *** fromString) $ chars x11
        charsEntsStr x12 = (id *** fromString) $ charss True x12

        -- loop round collecting characters, if the b is set including entity
        charss :: Bool -> ((Position,[Tag str]),[Out]) -> ( ((Position,[Tag str]),[Out]) , String)
        charss t x13 | Just a <- fromChr x13 = (y, a:b)
            where (y,b) = charss t (next x13)
        charss t x14 | t, isEntityName x14 = second (toString n ++) $ charss t $ addWarns m z
            where (y,a) = charsStr $ next x14
                  b = getEntityEnd y
                  z = skip isEntityEnd y
                  (n,m) = optEntityAttrib (a,b)
        charss t x15 | t, isEntityNumHex x15 = second (entityChr x15 a:) $ charss t z
            where (y,a) = chars $ next x15
                  z = skip isEntityEnd y
        charss t ((_,w),Pos p:xs) = charss t ((p,w),xs)
        charss t x16 | Just a <- fromWarn x16 = charss t $ (if optTagWarning then addWarns [TagWarning $ fromString a] else id) $ next x16
        charss _ x17 = (x17, [])

        -- utility functions
        next x18 = second (drop 1) x18
        skip f x19 = assert (isEof x19 || f x19) (next x19)
        addWarns ws x20@((p,w),y) = ((p, reverse (poss x20 ws) ++ w), y)
        pos ((p,_),_) rest = if optTagPosition then tagPosition p : rest else rest
        warn x21 s rest = if optTagWarning then pos x21 $ TagWarning (fromString s) : rest else rest
        poss x22 = concatMap (\w -> pos x22 [w]) 


entityChr x s | isEntityNum x = chr_ $ read s
              | isEntityHex x = chr_ $ fst $ maybe (error "head: empty list") NE.head (NE.nonEmpty (readHex s))
    where chr_ x' | inRange (toInteger $ ord minBound, toInteger $ ord maxBound) x' = chr $ fromInteger x'
                 | otherwise = '?'
entityChr _ _ = error "entityChr: unexpected arguments"


isEof (_,[]) = True; isEof _ = False
isChar (_,Char{}:_) = True; isChar _ = False
isTag (_,Tag{}:_) = True; isTag _ = False
isTagShut (_,TagShut{}:_) = True; isTagShut _ = False
isAttName (_,AttName{}:_) = True; isAttName _ = False
isAttVal (_,AttVal{}:_) = True; isAttVal _ = False
isTagEnd (_,TagEnd{}:_) = True; isTagEnd _ = False
isTagEndClose (_,TagEndClose{}:_) = True; isTagEndClose _ = False
isComment (_,Comment{}:_) = True; isComment _ = False
isCommentEnd (_,CommentEnd{}:_) = True; isCommentEnd _ = False
isEntityName (_,EntityName{}:_) = True; isEntityName _ = False
isEntityNumHex (_,EntityNum{}:_) = True; isEntityNumHex (_,EntityHex{}:_) = True; isEntityNumHex _ = False
isEntityNum (_,EntityNum{}:_) = True; isEntityNum _ = False
isEntityHex (_,EntityHex{}:_) = True; isEntityHex _ = False
isEntityEnd (_,EntityEnd{}:_) = True; isEntityEnd _ = False
isWarn (_,Warn{}:_) = True; isWarn _ = False

fromChr (_,Char x:_) = Just x ; fromChr _ = Nothing
fromWarn (_,Warn x:_) = Just x ; fromWarn _ = Nothing

getEntityEnd (_,EntityEnd b:_) = b
getEntityEnd _ = error "getEntityEnd: unexpected argument"


-- Merge all adjacent TagText bits
tagTextMerge :: StringLike str => [Tag str] -> [Tag str]
tagTextMerge (TagText x:xs) = TagText (strConcat (x:a)) : tagTextMerge b
    where
        (a,b) = f xs

        -- additional brackets on 3 lines to work around HSE 1.3.2 bugs with pattern fixities
        f (TagText x':xs') = (x':a',b')
            where (a',b') = f xs'
        f (TagPosition{}:(x''@TagText{}:xs'')) = f $ x'' : xs''
        f x1 = g x1 id x1

        g o op (p@TagPosition{}:(w@TagWarning{}:xs1)) = g o (op . (p:) . (w:)) xs1
        g o op (w@TagWarning{}:xs2) = g o (op . (w:)) xs2
        g _ op (p@TagPosition{}:(x2@TagText{}:xs3)) = f $ p : x2 : op xs3
        g _ op (x3@TagText{}:xs4) = f $ x3 : op xs4
        g o _ _ = ([], o)

tagTextMerge (x:xs) = x : tagTextMerge xs
tagTextMerge [] = []
