{-# LANGUAGE TypeFamilies #-}
module T17006 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

type family ConstType (a :: Type) :: Type where
  ConstType _ = Type

type family F (x :: ConstType a) :: Type where
  F (x :: ConstType a) = a

f :: F Int
f = let x = x in x
