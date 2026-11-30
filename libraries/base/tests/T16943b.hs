module Main(main) where

import Prelude (fromInteger)

import Data.List (cycle, length, scanr, take)
import Data.Function (($))
import Data.Int (Int)
import System.IO (print)

scoreWeek :: [Int] -> [[Int]]
scoreWeek xs =
  take 168
  $ scanr (:) []
  -- $ take (3*168)
  $ cycle xs

main = print $ length $ scoreWeek [1,2..168]

