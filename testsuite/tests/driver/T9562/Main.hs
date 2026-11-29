module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import D ( unsafeCoerce )

main = print $ (unsafeCoerce True :: Int)
