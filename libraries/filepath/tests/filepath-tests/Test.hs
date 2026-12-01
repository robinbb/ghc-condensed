module Main where

import Data.Function (($))
import System.IO (IO)

import TestGen (tests)
import Test.Tasty
import Test.Tasty.QuickCheck

main :: IO ()
main = defaultMain $ testProperties "doctests" tests

