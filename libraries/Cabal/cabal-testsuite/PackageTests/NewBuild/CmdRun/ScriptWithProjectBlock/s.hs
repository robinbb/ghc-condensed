#!/usr/bin/env cabal
{- cabal:
build-depends: base
-}
{- project:
optimization: 2
-}

import Prelude  -- prelude-imports: no dump; list the names by hand
main :: IO ()
main = putStrLn "Hello World"
