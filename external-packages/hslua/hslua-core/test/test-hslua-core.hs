{-|
Module      : Main
Copyright   : © 2017-2026 Albert Krewinkel
License     : MIT
Maintainer  : Albert Krewinkel <tarleb@hslua.org>

Tests for HsLua.Core.
-}
import Data.String (fromString)
import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Tasty (TestTree, defaultMain, testGroup)

import qualified HsLua.CoreTests

-- | Runs tests.
main :: IO ()
main = defaultMain tests

-- | HsLua core tests.
tests :: TestTree
tests = testGroup "hslua-core" [HsLua.CoreTests.tests]
