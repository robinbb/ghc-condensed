module Main where


import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import           Test.Hspec
import qualified Spec

main :: IO ()
main = do
  putStrLn "before spec"
  hspec Spec.spec
  putStrLn "after spec"
