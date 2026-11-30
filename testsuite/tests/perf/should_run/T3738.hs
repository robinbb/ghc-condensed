
module Main where

import Prelude (fromInteger)

import Data.List (map, (!!))
import Data.Int (Int)
import System.IO (print)
import Prelude (Num((+)))

import T3738a

{-# INLINE bar #-}
bar :: Int -> [Int]
bar x = map (+ 2) (foo x)

main = print (bar 2 !! 10000)
