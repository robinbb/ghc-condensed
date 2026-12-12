{-# LANGUAGE RequiredTypeArguments #-}

module T22326_fail_nonlinear where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

f :: forall (a :: Type) (b :: Type) -> ()
f (type _t) (type _t) = ()