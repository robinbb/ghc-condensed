module Main (main) where

import System.IO (IO)

import qualified OsPathSpec
import Test.Tasty

main :: IO ()
main = defaultMain OsPathSpec.tests
