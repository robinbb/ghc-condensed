module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Distribution.Extra.Doctest (defaultMainWithDoctests)

main :: IO ()
main = defaultMainWithDoctests "doctest"
