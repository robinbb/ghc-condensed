{-# LANGUAGE MagicHash #-}
{-# LANGUAGE UnboxedTuples #-}

module RepPolyTuple where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

foo :: forall (r :: RuntimeRep) (a :: TYPE r). () -> (# a, a, a #)
foo _ = (# bar (), bar (), bar () #)
  where
    bar :: forall (r' :: RuntimeRep) (a' :: TYPE r'). () -> a'
    bar _ = undefined
