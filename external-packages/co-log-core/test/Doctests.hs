module Main
       ( main
       ) where

import Data.String (fromString)

import Prelude

import System.FilePath.Glob (glob)
import Test.DocTest (doctest)

main :: IO ()
main = do
    sourceFiles <- glob "src/**/*.hs"
    doctest
        $ "-XDerivingStrategies"
        : "-XInstanceSigs"
        : "-XScopedTypeVariables"
        : "-XViewPatterns"
        : sourceFiles
