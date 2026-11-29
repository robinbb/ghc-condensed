module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import System.Directory
import System.Environment

main :: IO ()
main = do
  (source:target:_) <- getArgs
  copyFile source target
