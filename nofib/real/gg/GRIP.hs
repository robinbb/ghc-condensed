module GRIP where

import Prelude (fromInteger, maybe)
import Prelude (error)

import Data.List (dropWhile, elem, span)
import Data.Bool (Bool(True), otherwise)
import Data.Eq (Eq((/=), (==)))
import Data.Ord (Ord(max, (<=)))
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show)
import Prelude (Integral(div), Num((*), (+)))

import StdLib
import Parse
import qualified Data.List.NonEmpty as NE



akkumulate :: (state->a->(b,state)) -> state -> [a] -> ([b],state)
akkumulate _ st [] = ([],st)
akkumulate f st (a:as) = (b:bs,st'')
        where
        (b,st') = f st a
        (bs,st'') = akkumulate f st' as

getParameters :: [Line] -> ([PElement],Int,[Line])
getParameters lines = (pe,ticks,lines'')
        where
        (pe,ticks,lines'') = f [] 0 lines
        f l m [] = ([],m,l)
        f l m (l'@(Ln _ (Act _ _ _ _ _ t) _):more) = f (insert l' l) (max m t) more
        f l m (PEs x:more) = (x:xs,t,l')        where (xs,t,l') = f l m more
        f l m (_:more) = f l m more

getAct :: [PElement] -> [Line] -> [Activities]
getAct [] = aux (\_->True)
getAct pes = aux (\x->elem x pes)

aux _ [] = []
aux f ((Ln pe a _):more) | f pe = a:aux f more
                         | otherwise = aux f more
aux f (_:more) = aux f more

getSp :: [PElement] -> [Line] -> [Sparks]
getSp [] = aux' (\_->True)
getSp pes = aux' (\x->elem x pes)

aux' _ [] = []
aux' f ((Ln pe _ s):more) | f pe = s:aux' f more
                          | otherwise = aux' f more
aux' f (_:more) = aux' f more


scaleAct m a@(Act n i r g f t)  | m==t = a
                                | otherwise = Act n (i*c) (r*c) (g*c) (f*c) (t*c)
                                        where   c = m `div` t

data Sparks = Sp Int Int Int Int Int deriving (Show{-was:Text-},Eq)
        -- bucket sprkd sused resum lost

numberSp (Sp n _ _ _ _) = n
created (Sp _ s _ _ _) = s
used (Sp _ _ u _ _ ) = u
resumed (Sp _ _ _ r _) = r
lost (Sp _ _ _ _ l) = l

data Activities = Act Int Int Int Int Int Int deriving (Show{-was:Text-},Eq)
        -- bucket idle redn gc flush/read total

numberAct (Act b _ _ _ _ _) = b
idle (Act _ i _ _ _ _) = i
reduction (Act _ _ r _ _ _) = r
gc (Act _ _ _ g _ _) = g
flush (Act _ _ _ _ f _) = f
total (Act _ _ _ _ _ t) = t

data Line =  Ln PElement Activities Sparks | PEs PElement | BucketFull Int | Null deriving (Show{-was:Text-},Eq)

instance Parse Line where
        parseType ('B':string) =
                ((Ln pe (Act bucket idle' redn gc' (flush'+read) (idle'+redn+gc'+flush'+read+io))
                                (Sp bucket sprkd sused resum lost')),more)
                        where
                        (pe, p) = case parse string of { (pe',':':p') -> (pe', p'); _ -> error "parseType: unexpected value" }
                        (bucket, a) = case parse p of { (bucket',':':a') -> (bucket', a'); _ -> error "parseType: unexpected value" }
                        (idle',b) = parse a
                        (redn,c) = parse b
                        (gc',d) = parse c
                        (flush',e) = parse d
                        (read,k) = parse e
                        (_,f) = span ((/=) ' ') (whiteSpace k)
                        (sprkd,g) = parse f
                        (sused,h) = parse g
                        (resum,i) = parse h
                        (lost',j) = parse i
                        (io,more) = parse j
        parseType ('P':'S':string) = (PEs pe,more)
                where
                (pe,more) = parse (maybe (error "tail: empty list") NE.tail (NE.nonEmpty (dropWhile ((/=) 'r') string)))
--	parseType ('S':' ':string) = test (reverse string)
--			where
--			test ('.':'m':_) = (BucketFull x,"")
--			test _ = (Null,"")
--			(x,_) = parse string
        parseType string = (Null,string)

instance Ord Line where
        (<=) (Ln _ (Act b _ _ _ _ _) _) (Ln _ (Act b' _ _ _ _ _) _) = b<=b'
        (<=) _ _ = error "<=: unexpected arguments"

data PElement = PE String Int deriving (Eq,Show{-was:Text-})

instance Parse PElement where
        parseType string = (PE name no,more)
                where
                (name, a) = case span ((/=) '.') string of { (name','.':a') -> (name', a'); _ -> error "parseType: unexpected value" }
                (no,more) = parse a

