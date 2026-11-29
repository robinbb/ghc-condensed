module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Foo
import System.Exit

main :: IO ()
main | fooTest [] = exitSuccess
     | otherwise = exitFailure
