module ShouldCompile where

import Prelude

{-# SPECIALISE f :: Int -> Int #-}
f n = n + 1
