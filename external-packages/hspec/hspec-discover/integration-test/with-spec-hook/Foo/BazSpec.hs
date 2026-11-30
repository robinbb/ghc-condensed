module Foo.BazSpec (spec) where


import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import           Test.Hspec

spec :: SpecWith String
spec = do
  it "should be 23" (`shouldBe` "23")
