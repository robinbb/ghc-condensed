--module Parse(Parse(..),whiteSpace,separatedBy) where
--import StdLib
module ShouldSucceed where

import Prelude (fromInteger, maybe)
import Prelude (($))
import Prelude (error)

import Data.List (all, dropWhile, length, map, null, (++))
import Data.Bool (Bool(True))
import Data.Function ((.))
import Data.Eq (Eq((/=)))
import Data.Ord (Ord((>=)))
import Data.Int (Int)
import Data.String (String)
import Prelude (Num((*), (+), (-)), (^))

import Data.Char
import qualified Data.List.NonEmpty as NE

class Parse a where
       parseFile :: String -> [a]
       parseLine :: String -> a
       parseType :: String -> (a,String)
       parse :: String -> (a,String)
       forced :: a -> Bool

       parseFile string | all forced x = x
                       where x = map parseLine (lines' string)
       parseFile _ = error "parseFile: unexpected argument"
       parseLine = pl . parse where pl (a,_) = a
       parse = parseType . whiteSpace
       forced _ = True

instance Parse Int where
       parseType str = pl (span' isDigit str)
               where    pl (l,r) = (strToInt l,r)
       forced n | n>=0 = True
       forced _ = error "forced: unexpected argument"

instance Parse Char where
       parseType (ch:str) = (ch,str)
       parseType _ = error "parseType: unexpected argument"
       forced _ = True

instance (Parse a) => Parse [a] where
        parseType more = (map parseLine (separatedBy ',' (l++",")),out)
                       where    (l, out) = (\case { (l',']':out') -> (l', out'); _ -> error "parseType: unexpected value" }) $ span' (\x->x/=']') (maybe (error "tail: empty list") NE.tail (NE.nonEmpty more))
        forced = all forced

separatedBy :: Char -> String -> [String]
separatedBy _ [] = []
separatedBy ch xs = twaddle ch (span' (\x->x/=ch) xs)
               where    twaddle ch' (l,_:r) = l:separatedBy ch' r
                        twaddle _ _ = error "twaddle: unexpected arguments"

whiteSpace :: String -> String
whiteSpace = dropWhile isSpace

span' :: (a->Bool) -> [a] -> ([a],[a])
span' _ [] = ([],[])
span' p (x:xs') | p x = fixLeak x (span' p xs') where fixLeak x' (xs,ys) = (x':xs,ys)
span' _ xs = ([],xs)

lines' :: [Char] -> [[Char]]
lines' "" = []
lines' s = plumb (span' ((/=) '\n') s)
       where   plumb (l,s') = l:if null s' then [] else lines' (maybe (error "tail: empty list") NE.tail (NE.nonEmpty s'))

strToInt :: String -> Int
strToInt x = strToInt' (length x-1) x
      where   strToInt' _ [] = 0
              strToInt' x' (a:l) = (charToInt a)*(10^x') + (strToInt' (x'-1) l)

charToInt :: Char -> Int
charToInt x = (ord x - ord '0')
