{-# LANGUAGE RequiredTypeArguments #-}

module T23740g where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data T k (id::length) (b::k) :: k2 -> length -> Type