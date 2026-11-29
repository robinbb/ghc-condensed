module OpaqueParseWarn2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: Num a => a -> a
f = (+1)
{-# OPAQUE f #-}
{-# INLINE f #-}
