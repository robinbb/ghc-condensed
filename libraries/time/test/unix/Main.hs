module Main where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import System.IO (IO)

import Test.Format.Format
import Test.LocalTime.TimeZone
import Test.Tasty

tests :: TestTree
tests = testGroup "Time" [testGroup "Format" testFormat, testGroup "LocalTime" [testTimeZone]]

main :: IO ()
main = defaultMain tests
