module TyCon where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Unbound.Generics.LocallyNameless (Alpha (..))
import {-# SOURCE #-} Type   (TyName)

data AlgTyConRhs
  = NewTyCon TyName

instance Alpha AlgTyConRhs where
  isTerm (NewTyCon nm) = isTerm nm
