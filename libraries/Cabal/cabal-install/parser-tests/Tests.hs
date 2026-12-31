module Main where

import Test.Tasty (defaultMain)
import Tests.ParserTests (parserTests)
import Prelude

main :: IO ()
main = defaultMain parserTests
