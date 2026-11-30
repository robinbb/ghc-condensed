{-# OPTIONS_GHC -O #-}
module Main where

import Prelude (fromInteger, negate)

import Data.Int (Int)
import System.IO (IO, print)
import Prelude (fromIntegral)

import Numeric.Natural

i :: Int
i = -10

main :: IO ()
main = let n :: Natural
           n = fromIntegral i
        in print n
