module Main where

import Prelude

{-# NOINLINE x #-}
x = "foo"

main = putStrLn (show x)
