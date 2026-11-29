module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import System.Environment
import System.Process

main = do
  cabal_proc <- getEnv "CABAL_EXTERNAL_CABAL_PATH"
  other_var <- getEnv "OTHER_VAR"
  putStrLn ("OTHER_VAR is set to: " ++ other_var)
  callProcess cabal_proc ["--version"]

