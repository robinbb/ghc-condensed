module Main where


import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Test.Hspec
import Spec

main :: IO ()
main = do
  putStrLn "before spec"
  hspec spec
  putStrLn "after spec"
