{-# LANGUAGE TypeFamilies #-}

module T17021b where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data family Fix (f :: Type -> k) :: k
type family F (a :: Type) :: Type where
  F Int = Type -> Type
data instance Fix (f :: Type -> F Int) :: F Int
