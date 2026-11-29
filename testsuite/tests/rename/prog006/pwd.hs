
module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import System.Directory
import System.Environment

main :: IO ()
main = do d <- getCurrentDirectory
          putStr $ concatMap f d
    where f '\\' = "/"
          f c    = [c]

