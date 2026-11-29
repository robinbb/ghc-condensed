module Main where

import Data.List (length)
import Data.Function (($))
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (Integer, (^))

main :: IO()
main = print $ length [1..(2^(20::Int)::Integer)]
