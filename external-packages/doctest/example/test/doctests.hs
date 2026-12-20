module Main where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import           Test.DocTest

main :: IO ()
main = doctest ["-isrc", "src/Example.hs"]
