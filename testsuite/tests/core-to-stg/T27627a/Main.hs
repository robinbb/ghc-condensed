module Main where

import Prelude (fromInteger)

import Data.Int (Int)
import System.IO (IO, print)

import Caller

main :: IO ()
main = print (a (3 :: Int))
