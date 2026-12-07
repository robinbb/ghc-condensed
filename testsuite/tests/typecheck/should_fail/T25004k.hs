{-# LANGUAGE RequiredTypeArguments, EmptyCase #-}

module T25004k where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

f :: ((forall k. forall (xs :: k) -> ()) -> r) -> r
f cont = cont (\case {})
