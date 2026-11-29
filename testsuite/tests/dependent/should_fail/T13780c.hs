{-# LANGUAGE GADTs #-}
{-# LANGUAGE TypeFamilies #-}
module T13780c where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind
import T13780b

type ElimBool :: (Bool -> Type) -> forall (b :: Bool) -> Sing b -> p False -> p True -> p b
type family ElimBool p b s pFalse pTrue where
  ElimBool _ _ SFalse pFalse _ = pFalse
  ElimBool _ _ STrue  _ pTrue  = pTrue
