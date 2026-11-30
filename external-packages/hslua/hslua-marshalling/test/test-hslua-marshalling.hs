{-|
Module      : Main
Copyright   : © 2017-2026 Albert Krewinkel
License     : MIT
Maintainer  : Albert Krewinkel <tarleb@hslua.org>

Tests for HsLua.
-}
import Data.String (fromString)
import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Tasty (TestTree, defaultMain, testGroup)

import qualified HsLua.MarshallingTests

main :: IO ()
main = defaultMain tests

-- | HSpec tests
tests :: TestTree
tests = testGroup "HsLua" [HsLua.MarshallingTests.tests]
