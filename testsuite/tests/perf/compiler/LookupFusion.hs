module Main where

import Prelude (fromInteger)

import Data.List (lookup)
import Data.Function (($))
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (Num((+)), (^))

import Data.List (iterate')

main :: IO ()
main = print $ lookup (2^20) $ iterate' (\(!k,!v) -> (k + 1, v + 2)) (0 :: Int, 0 :: Int)
