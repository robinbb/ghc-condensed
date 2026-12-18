{-# LANGUAGE CPP #-}
{-# LANGUAGE OverloadedLists #-}
module Data.Version.OrphansSpec (main, spec) where

import Control.Monad ((>>))
import GHC.IsList (fromListN)
import Prelude (fromInteger)

import Data.Function (($))
import System.IO (IO)

import Test.Hspec

import Data.Data
import Data.Orphans ()
import Data.Version

main :: IO ()
main = hspec spec

spec :: Spec
spec = do
  describe "Data Version instance" $
    it "allows obtaining a Version constructor" $
      dataTypeName (dataTypeOf (Version [1,2,3] [])) `shouldBe`
        -- In GHC 9.10 and later, Version is defined in
        -- GHC.Internal.Data.Version (in the ghc-internal library).
        "GHC.Internal.Data.Version.Version"

  describe "IsList Version instance" $
    it "creates a Version from an Int list" $
      [1,2,3] `shouldBe` Version [1,2,3] []
