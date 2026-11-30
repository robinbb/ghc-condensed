module Data.STRef.CompatSpec (main, spec) where

import Prelude (fromInteger)

import Data.Function (($))
import Data.Int (Int)
import System.IO (IO)
import Prelude (Num((+)))

import           Test.Hspec

import           Control.Monad
import           Control.Monad.ST
import           Data.STRef.Compat

main :: IO ()
main = hspec spec

spec :: Spec
spec =
  describe "modifySTRef'" $
    it "should mutate the contents of an STRef strictly" $
      shouldBe (1000000 :: Int) $ runST $ do
        ref <- newSTRef 0
        replicateM_ 1000000 $ modifySTRef' ref (+1)
        readSTRef ref
