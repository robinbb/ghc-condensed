module Main where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.Function (($))
import Data.Int (Int)
import System.IO (print)
import Prelude (Integer, Num((+)))

-- Stack overflow if the tail recursion does not work

goInt :: Integer -> Integer -> Int
goInt 500 100000 = 0
goInt   x 100000 = goInt (x+1) 1
goInt   x      y = goInt x     (y+1)

main = print $ goInt 1 1
