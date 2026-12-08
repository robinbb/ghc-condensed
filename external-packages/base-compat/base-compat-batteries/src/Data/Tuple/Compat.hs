{-# LANGUAGE CPP, PackageImports #-}
{-# LANGUAGE PatternSynonyms #-}
-- | This uses the @OneTuple@ compatibility library to backport 'Solo' to old
-- versions of GHC.
module Data.Tuple.Compat
  (
#if 1
    Solo(MkSolo, Solo)
#elif 1
    Solo(Solo)
  , pattern MkSolo
#else
    Solo(MkSolo, Solo)
#endif
  , getSolo
  , fst
  , snd
  , curry
  , uncurry
  , swap
  ) where


#if 1

import "base-compat" Data.Tuple.Compat
#elif 1
import "base-compat" Data.Tuple.Compat
import "OneTuple" Data.Tuple.Solo (pattern MkSolo)
#elif 1
import "base-compat" Data.Tuple.Compat
import "OneTuple" Data.Tuple.Solo (pattern MkSolo, getSolo)
#else
import "base" Data.Tuple
import "OneTuple" Data.Tuple.Solo
#endif
