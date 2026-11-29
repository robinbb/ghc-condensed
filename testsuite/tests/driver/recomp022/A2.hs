module A (foo) where

import Prelude  -- prelude-imports: no dump; list the names by hand

{-# OPAQUE foo #-}
foo :: Int -> Int
foo x = x + n
  where n = 1 :: Int
