module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Test.DocTest

main :: IO ()
main = doctest
    [ "src/Turtle/Pattern.hs"
    , "src/Turtle/Format.hs"
    , "src/Turtle/Line.hs"
    ]
