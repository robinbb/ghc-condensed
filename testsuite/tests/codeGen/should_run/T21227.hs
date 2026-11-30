module Main where

import Prelude (fromRational, negate)

import Data.List (sum)
import Data.Function (($))
import System.IO (IO, print)
import Prelude (Double, Fractional(recip), Num((*), (+)))

f :: Double -> Double
f x = sum [recip $ i * (i + x) + 0.0 :: Double | i <- [-99.5 .. 99.5]]

main :: IO ()
main = print (f 0.5)
