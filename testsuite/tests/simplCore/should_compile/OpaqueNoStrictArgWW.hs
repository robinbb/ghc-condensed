module OpaqueNoStrictArgWW where

import Prelude

f :: Int -> Int
f x = x + 1
{-# OPAQUE f #-}
