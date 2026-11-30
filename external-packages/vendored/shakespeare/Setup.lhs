#!/usr/bin/env runhaskell

> module Main where
> import Prelude  -- prelude-imports: no dump; list the names by hand
> import Distribution.Simple
> import System.Cmd (system)

> main :: IO ()
> main = defaultMain
