module Main where

import Prelude (fromInteger)

import Data.List (map)
import Data.Function (($))
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (Num((+)))

import Data.Semigroup

adder :: Int -> Endo Int
adder n = stimes n (Endo (+ 1))

main :: IO ()
main = print $ map (\n -> appEndo (adder n) 0) [0 .. 5]
