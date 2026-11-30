
-- In 6.13 this stack overflowed

module Main (main) where

import Prelude (fromInteger, fromRational)

import Data.List (map, sum)
import Data.Function (($))
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (Double, Fractional((/)), Num((*), (+), (-)), fromIntegral)

main :: IO ()
main = let n = 1000000
       in print $ integrate n (1 / fromIntegral n)

integrate :: Int -> Double -> Double
integrate n h = h * (sum (map area [1..n]))
    where area :: Int -> Double
          area i = let x = h * (fromIntegral i - 0.5)
                   in 4 / (1 + x*x)

