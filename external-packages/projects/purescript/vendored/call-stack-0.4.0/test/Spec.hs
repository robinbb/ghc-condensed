module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Test.Hspec

import qualified Data.CallStackSpec

spec :: Spec
spec = do
  describe "Data.CallStack" Data.CallStackSpec.spec

main :: IO ()
main = hspec spec
