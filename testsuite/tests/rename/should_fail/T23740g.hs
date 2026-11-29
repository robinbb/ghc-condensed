{-# LANGUAGE RequiredTypeArguments #-}

module T23740g where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data T k (id::head) (b::k) :: k2 -> head -> Type