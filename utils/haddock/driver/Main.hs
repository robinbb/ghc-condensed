module Main where

import Control.Monad (Monad((>>=)))
import System.IO (IO)

import Documentation.Haddock (haddock)
import GHC.ResponseFile (getArgsWithResponseFiles)

main :: IO ()
main = getArgsWithResponseFiles >>= haddock
