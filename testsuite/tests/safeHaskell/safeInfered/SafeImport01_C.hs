{-# LANGUAGE GHC2024 #-}
{-# LANGUAGE Unsafe #-}
-- | GHC2024 does too, and the mark is Unsafe
module SafeImport01_C where

import Prelude

import safe SafeImport01_A (a)

x :: Int
x = a
