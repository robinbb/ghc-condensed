{-# LANGUAGE CPP, PackageImports #-}
{-# LANGUAGE PatternSynonyms #-}
-- | This uses the @OneTuple@ compatibility library to backport 'Solo' to old
-- versions of GHC.
module Data.Tuple.Compat
  (
    Solo(MkSolo, Solo)
  , getSolo
  , fst
  , snd
  , curry
  , uncurry
  , swap
  ) where



import "base-compat" Data.Tuple.Compat
