{-# LANGUAGE TypeFamilies #-}
module T16110_Fail1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

class C (a :: Type) where
  type T1 a b
  type forall. T1 a b = Either a b

  type T2 a b
  type forall _dup _dup _dup a b. T2 a b = Either a b

  type T3 a b
  type forall (a :: a) b. T3 a b = Either a b

  type T4 a b
  type forall (a :: _k) _k b. T4 a b = Either a b
