{-# OPTIONS_GHC -fdefer-type-errors #-}

module Main where

import Prelude (fromInteger)

import Data.Int (Int)
import System.IO (IO, putStrLn)

a = ["x", 1 :: Int]

main :: IO ()
main = putStrLn "Hello World"

