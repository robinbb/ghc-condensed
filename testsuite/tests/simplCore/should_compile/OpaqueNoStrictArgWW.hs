module OpaqueNoStrictArgWW where

import Prelude (fromInteger)

import Data.Int (Int)
import Prelude (Num((+)))

f :: Int -> Int
f x = x + 1
{-# OPAQUE f #-}
