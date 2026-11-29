module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

{-# NOINLINE foo #-}
foo = putStrLn "Hello World!"

main = foo
