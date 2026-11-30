module Data.Foldable.CompatSpec (main, spec) where

import Prelude (fromInteger)

import Data.Function (($))
import Data.Ord (Ord(compare))
import Data.Int (Int)
import System.IO (IO)

import            Test.Hspec
import            Data.Foldable.Compat

main :: IO ()
main = hspec spec

spec :: Spec
spec = do
  describe "maximumBy" $ do
    it "runs in constant space" $ do
      maximumBy compare [1..10000] `shouldBe` (10000 :: Int)
