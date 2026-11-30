module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import qualified Properties
import qualified Units

main = do
  Properties.main
  Units.main