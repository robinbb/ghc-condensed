{-# LANGUAGE UnboxedSums #-}

module Main where

import Prelude (fromInteger)

import Data.Bool (Bool(True))
import Data.Function (($))
import System.IO (IO, print)

import T14051a

main :: IO ()
main = print $ case func () of
  (# True | #) -> 123
  _ -> 321
