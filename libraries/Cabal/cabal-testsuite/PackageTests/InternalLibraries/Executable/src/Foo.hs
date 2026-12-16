module Foo where
import Prelude  -- prelude-imports: no dump; list the names by hand
{-# NOINLINE foo #-}

foo :: Int -> Int
foo x = x + 23
