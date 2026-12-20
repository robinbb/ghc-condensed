module Main where

import Test.Tasty (defaultMain)
import Tests.ParserTests (parserTests)
import System.IO (IO)

main :: IO ()
main = defaultMain parserTests
