{-# LANGUAGE TypeFamilies #-}
module T23514a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Types

type F :: Type -> forall k. Maybe k
type family F x where
  F Int @Type = Just Bool
  F Int       = Just Either
