#! /usr/bin/env cabal
{- cabal:
build-depends: base >= 4.3 && <5
-}
{-# LANGUAGE BangPatterns #-}

import Prelude

main :: IO ()
main = putStrLn "Hello World"
