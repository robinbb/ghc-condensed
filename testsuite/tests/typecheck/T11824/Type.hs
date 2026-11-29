module Type where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Unbound.Generics.LocallyNameless (Alpha (..),Name)
import TyCon

data TType = VarTy

type TyName = Name TType

instance Alpha TType where
  isTerm VarTy = False
