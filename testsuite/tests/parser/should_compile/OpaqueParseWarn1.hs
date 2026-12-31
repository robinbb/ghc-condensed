module OpaqueParseWarn1 where

import Prelude

f :: Num a => a -> a
f = (+1)
{-# OPAQUE f #-}
{-# SPECIALISE f :: Int -> Int #-}
