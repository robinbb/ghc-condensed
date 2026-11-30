module Main where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Function (($))
import System.IO (IO)

import Test.Tasty (defaultMain, testGroup)

import qualified Control.Monad.Catch.Tests

main :: IO ()
main = defaultMain $
  testGroup "exceptions"
    [ Control.Monad.Catch.Tests.tests
    ]
