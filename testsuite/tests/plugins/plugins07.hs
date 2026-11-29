module Main where

import Text.Show (Show(show))
import System.IO (putStrLn)

{-# NOINLINE x #-}
x = "foo"

main = putStrLn (show x)
