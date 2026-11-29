module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import System.Environment
import System.Exit

main = do
  getArgs >>= print
  exitWith (ExitFailure 99)
