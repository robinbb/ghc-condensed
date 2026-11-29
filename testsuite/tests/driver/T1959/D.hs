module D (f) where

import Data.Int (Int)

import E

{-# INLINE f #-}
f :: Int -> Int
f x = h x
