{-# Language DerivingVia #-}

module T18130Fail where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Functor.Classes
import Data.Kind

newtype Par a b = Par (a, b)
  deriving Eq
  via (a, b)
   :: Type -> Type

  deriving Eq1
  via (,) a
   :: Type -> Type

  deriving Eq2
  via (,)
   :: Type -> Type -> Type
