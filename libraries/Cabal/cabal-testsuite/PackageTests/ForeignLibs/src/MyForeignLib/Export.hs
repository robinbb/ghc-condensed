{-# LANGUAGE ForeignFunctionInterface #-}
module MyForeignLib.Export
  ( foo ) where

import Prelude  -- prelude-imports: no dump; list the names by hand
import MyForeignLib.AnotherVal ()

foo :: Int -> Int
foo x = x + 1

foreign export ccall foo :: Int -> Int
