{-# LANGUAGE TypeFamilies #-}
module T23778 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data family D :: Type -> Type
data instance forall _d u _v. D u = MkD1 | MkD2 u
