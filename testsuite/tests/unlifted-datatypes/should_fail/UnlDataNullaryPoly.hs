{-# LANGUAGE UnliftedDatatypes #-}

module UnlDataNullaryPoly where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts
import GHC.Types

type T :: TYPE (BoxedRep l)
data T = MkT -- Not OK, we get (MkT :: forall l. T @l :: TYPE (BoxedRep l)) which is ill-kinded.
