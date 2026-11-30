module Main (main) where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import System.IO (IO)

import qualified OsPathSpec
import Test.Tasty

main :: IO ()
main = defaultMain OsPathSpec.tests
