module Main (main) where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import System.IO (IO)

import           Test.Tasty.Bench
import qualified BenchOsString
import qualified BenchPosixString
import qualified BenchWindowsString


main :: IO ()
main = do
  defaultMain [ BenchOsString.benchMark
              , BenchPosixString.benchMark
              , BenchWindowsString.benchMark
              ]

