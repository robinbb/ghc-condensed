module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import System.IO (IO)

import Test.Tasty ( defaultMain, testGroup, TestTree )
import GHC.Tests (ghcTests)
import ShowTix.Tests (showTixTests)
import Report.Tests (reportTests)
import Version.Tests (versionTests)
import Map.Tests (mapTests)
import Markup.Tests (markupTests)
import Sum.Tests (sumTests)
import Combine.Tests (combineTests)

main :: IO ()
main = defaultMain tests

tests :: TestTree
tests = testGroup "hpc" [ ghcTests, showTixTests, reportTests, versionTests, mapTests, sumTests, combineTests, markupTests]
