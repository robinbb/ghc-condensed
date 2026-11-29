{-# LANGUAGE TypeFamilies #-}

module T18640c where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

type F1 :: forall k -> Type
type family F1 k :: Type

type F2 :: forall x. forall k -> x
type F2 k = F1 k
