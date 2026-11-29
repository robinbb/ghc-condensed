module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import System.Environment

main = getArgs >>= print
