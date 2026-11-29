module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import System.Environment

main = do
  args <- getArgs
  case args of
    ["--help"] -> putStrLn "I am helping with the aaaa command"
    _ -> putStrLn "aaaa"
