-- !!! Test that length doesn't give a stack overflow

module Main (main) where

import Prelude (fromInteger)

import Data.List (filter, length)
import Data.Function (($))
import System.IO (IO, print)
import Prelude (odd)

main :: IO ()
main = print $ length $ filter odd [0 .. 9999999]

