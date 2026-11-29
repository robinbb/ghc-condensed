{-# LANGUAGE ForeignFunctionInterface #-}
module T4464H where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: Int -> Int
f x = x + 1

foreign export ccall f :: Int -> Int
