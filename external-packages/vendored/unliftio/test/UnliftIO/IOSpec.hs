module UnliftIO.IOSpec (spec) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Test.Hspec
import UnliftIO.IO
import Control.Concurrent (threadDelay)

spec :: Spec
spec = do
  describe "getMonotonicTime" $ do
    it "increases" $ do
      x <- getMonotonicTime
      threadDelay 5000
      y <- getMonotonicTime
      y - x `shouldSatisfy` (>= 5e-3)
