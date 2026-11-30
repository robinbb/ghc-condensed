{-# LANGUAGE ImplicitParams #-}
module Main where

import Prelude (fromInteger)

import Data.Int (Int)
import System.IO (IO, print)

import GHC.Classes

instance IP "x" Int where
  ip = 21

baz :: (?x :: Int) => Int
baz = ?x

main :: IO ()
main  = let ?x = 42
        in print baz
