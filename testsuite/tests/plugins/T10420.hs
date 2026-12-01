module Main where

import Text.Show (Show(show))
import System.IO (putStrLn)

import T10420a ()
import RuleDefiningPlugin ()
{-# NOINLINE x #-}
x = "foo"

main = putStrLn (show x)
