module OpaqueParseWarn1 where

import Prelude (fromInteger)

import Data.Int (Int)
import Prelude (Num((+)))

f :: Num a => a -> a
f = (+1)
{-# OPAQUE f #-}
{-# SPECIALISE f :: Int -> Int #-}
