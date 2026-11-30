module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import qualified GetTests
import qualified RoundTrip

import Test.Framework.Runners.Console


main :: IO ()
main  = defaultMain
  [ GetTests.tests
  , RoundTrip.tests
  ]
