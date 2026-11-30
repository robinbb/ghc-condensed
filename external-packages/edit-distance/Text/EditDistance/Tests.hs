module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Text.EditDistance.Tests.Properties

import Test.Framework

import Data.Monoid


main :: IO ()
main = defaultMain $ map (plusTestOptions $ mempty { topt_maximum_generated_tests = Just 1000 }) tests
