
module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

------------------------------------------------------------------------------
import           Test.Hspec
import           Data.Map.Syntax.Tests


------------------------------------------------------------------------------
main :: IO ()
main = hspec $ do
  describe "simple insertions" insTests
  describe "monoid laws" monoidLaws
  describe "nested block insertions" nestingTests
