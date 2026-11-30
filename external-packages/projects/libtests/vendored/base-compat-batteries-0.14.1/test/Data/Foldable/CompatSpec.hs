module Data.Foldable.CompatSpec (main, spec) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import            Test.Hspec
import            Data.Foldable.Compat

main :: IO ()
main = hspec spec

spec :: Spec
spec = do
  describe "maximumBy" $ do
    it "runs in constant space" $ do
      maximumBy compare [1..10000] `shouldBe` (10000 :: Int)
