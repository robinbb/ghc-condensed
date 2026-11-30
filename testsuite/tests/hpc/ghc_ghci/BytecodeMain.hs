module Main where

import Prelude (fromInteger)

import Data.Int (Int)
import System.IO (IO, print)
import Prelude (Num((*), (+)))

inc :: Int -> Int
inc x = x + 1

double :: Int -> Int
double x = x * 2

main :: IO ()
main = print (double (inc 1011))
