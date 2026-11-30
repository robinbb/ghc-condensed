module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import qualified Windows
import qualified Posix

import Test.Hspec

-- | Test suite entry point, returns exit failure if any test fails.
main :: IO ()
main = hspec $ do
    describe "Path.Windows" Windows.spec
    describe "Path.Posix" Posix.spec
