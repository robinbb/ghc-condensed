{-# LANGUAGE CPP #-}
#if __GLASGOW_HASKELL__ >= 702
{-# LANGUAGE Safe #-}
#endif
#if 1
{-# LANGUAGE PatternSynonyms #-}
#endif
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
#if 1
  , Solo(MkSolo,Solo)
#elif 1
  , Solo(Solo)
#endif
#if 1
  , getSolo
#endif
  ) where

import Data.Tuple

#if !(MIN_VERSION_base(4,16,0)) && 1
import GHC.Tuple (Solo(..))
#endif

#if 1 && !(1)
import GHC.Tuple (getSolo)
#endif
