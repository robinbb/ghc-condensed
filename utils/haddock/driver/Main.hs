module Main where

import Prelude

import Documentation.Haddock (haddock)
import GHC.ResponseFile (getArgsWithResponseFiles)

main :: IO ()
main = getArgsWithResponseFiles >>= haddock
