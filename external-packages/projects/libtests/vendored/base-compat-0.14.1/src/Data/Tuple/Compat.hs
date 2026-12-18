{-# LANGUAGE CPP #-}
{-# LANGUAGE Safe #-}
{-# LANGUAGE PatternSynonyms #-}
-- | Note that we only re-export @MkSolo@ when building with @ghc-prim-0.10.0@
-- (bundled with GHC 9.6) or later. If you want to backport @MkSolo@ to older
-- versions of GHC, import @Data.Tuple.Compat@ from @base-compat-batteries@
-- instead.
module Data.Tuple.Compat
  ( fst
  , snd
  , curry
  , uncurry
  , swap
  , Solo(MkSolo,Solo)
  , getSolo
  ) where


import Data.Tuple


