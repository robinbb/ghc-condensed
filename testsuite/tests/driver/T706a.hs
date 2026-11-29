{-# LANGUAGE Haskell2010 #-}
module T706 where

import Prelude  -- prelude-imports: no dump; list the names by hand

foreign export ccall f :: Int -> Int

f :: Int -> Int
f x = x + 1
