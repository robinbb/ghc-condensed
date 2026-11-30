module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import qualified Config
import qualified Simple

main :: IO ()
main = do
  Simple.main
  Config.main

