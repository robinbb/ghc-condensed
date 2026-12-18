-- !!! Wentworth's version of a program to generate
-- !!! all the expansions of a generalised regular expression
-- !!!
--
-- RJE: Modified so it only outputs the number of characters in the output,
-- rather that the output itself, thus avoiding having to generate such a
-- huge output file to get a reasonable execution time.

module Main (main, numchars) where

import Control.Monad (fail, (>>=))
import Prelude (fromInteger)
import Prelude (error)

import Data.List (concat, foldl, length, map, reverse, span, sum, (++))
import Data.Bool (otherwise)
import Data.Function (($))
import Data.Eq (Eq((/=)))
import Data.Ord (Ord(max, (<), (<=)))
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))
import System.IO (print)
import Prelude (Num((*), (+), (-)))

import Data.Char
import Control.Monad (replicateM_)
import System.Environment
import NofibUtils (hash)

main = replicateM_ 500 $ do
  (regex:_) <- getArgs
  print (hash (concat (expand regex)))

numchars :: [String] -> Int
numchars l = sum $ map length l

expand []       = [""]
expand ('<':x)  = numericRule x
expand ('[':x)  = alphabeticRule x
expand x        = constantRule x

constantRule (c:rest) = [ c:z | z <- expand rest ]
constantRule _ = error "constantRule: unexpected argument"

alphabeticRule (a:'-':b:']':rest)
  | a <= b      = [c:z | c <- [a..b],         z <- expand rest]
  | otherwise   = [c:z | c <- reverse [b..a], z <- expand rest]
alphabeticRule _ = error "alphabeticRule: unexpected argument"

numericRule x
  = [ pad (show i) ++ z
        | i <- if u < v then [u..v] else [u,u-1..v]
        , z <- expand s ]
  where
    (p, q) = case span (/= '-') x of { (p',_:q') -> (p', q'); _ -> error "alphabeticRule: unexpected value" }
    (r, s) = case span (/= '>') q of { (r',_:s') -> (r', s'); _ -> error "alphabeticRule: unexpected value" }
    (u,v)   = (mknum p, mknum r)
    mknum s'' = foldl (\ u' c -> u' * 10 + (ord c - ord '0')) 0 s''
    pad s1   = [ '0' | _ <- [1 .. (width-(length s1))]] ++ s1
    width   = max (length (show u)) (length (show v))
