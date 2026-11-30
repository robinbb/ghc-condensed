module Main where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.Function (($))
import System.IO (print)
import Prelude (Num((+), (-)))

main = print $ fib 20

fib 0 = 0
fib 1 = 1
fib n = fib (n-1) + fib (n-2)
