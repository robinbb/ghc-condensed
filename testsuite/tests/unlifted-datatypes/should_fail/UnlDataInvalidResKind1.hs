{-# LANGUAGE UnliftedDatatypes #-}

module UnlDataInvalidResKind1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts
import GHC.Types

type T :: Type -> TYPE IntRep
data T a = MkT Int
