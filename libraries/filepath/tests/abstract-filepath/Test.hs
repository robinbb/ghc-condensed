module Main (main) where

import Prelude

import qualified OsPathSpec
import Test.Tasty

main :: IO ()
main = defaultMain OsPathSpec.tests
