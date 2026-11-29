module T25255 where

import Prelude  -- prelude-imports: no dump; list the names by hand

foreign export ccall foo :: Int -> Int

foo :: Int -> Int
foo x = x + 10
