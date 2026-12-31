module D (f) where

import Prelude

import E

{-# INLINE f #-}
f :: Int -> Int
f x = h x
