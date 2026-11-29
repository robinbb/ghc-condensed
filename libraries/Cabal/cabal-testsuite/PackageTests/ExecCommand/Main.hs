
module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import System.Environment
import System.Exit
import System.IO

main :: IO ()
main = do
  args <- getArgs
  case args of
    ["--required", "foo"] -> pure ()
    other -> die $ "Unexpected arguments: " ++ show other
