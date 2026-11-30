module Foo where
{-# NOINLINE foo #-}
import Prelude  -- prelude-imports: no dump; list the names by hand

foo :: Int -> Int
foo x = x + 23
