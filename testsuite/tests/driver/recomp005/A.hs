module A where

import Prelude

f :: Int -> Int
f x = x + 1
{-# NOINLINE [1] f #-}
