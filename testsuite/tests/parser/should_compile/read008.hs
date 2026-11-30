module ShouldCompile where

import Prelude (fromInteger)

import Data.Int (Int)
import Prelude (Num((+)))

{-# SPECIALISE f :: Int -> Int #-}
f n = n + 1
