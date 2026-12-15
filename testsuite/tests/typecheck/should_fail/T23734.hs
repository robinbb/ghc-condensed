{-# LANGUAGE TypeFamilies #-}
module T23734 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

type family F
type instance forall _a. F = ()

type family G where
  forall _b. G = ()

class C where
  type family H
  type forall _c. H = ()

data family D :: Type
data instance forall (_d :: Type). D = MkD
