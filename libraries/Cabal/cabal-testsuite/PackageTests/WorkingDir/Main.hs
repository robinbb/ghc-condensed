module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Dep(foo)

main :: IO ()
main = print foo
