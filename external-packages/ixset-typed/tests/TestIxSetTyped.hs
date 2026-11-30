module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Test.Tasty
import Data.IxSet.Typed.Tests (allTests)

main :: IO ()
main = defaultMain allTests
