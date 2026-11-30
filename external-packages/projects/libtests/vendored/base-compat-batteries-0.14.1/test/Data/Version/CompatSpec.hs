module Data.Version.CompatSpec (spec) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import           Test.Hspec
import           Data.Version.Compat

spec :: Spec
spec = do
  describe "makeVersion" $
    it "constructs a tagless Version" $
      makeVersion [1,2,3] `shouldBe` Version [1,2,3] []
