{-# LANGUAGE GADTs #-}

module SAKS_005 where

import Data.Maybe (Maybe)
import Data.Int (Int)

import Data.Kind (Type, Constraint)

type TypeRep :: forall k. k -> Type
data TypeRep a where
  TyInt   :: TypeRep Int
  TyMaybe :: TypeRep Maybe
  TyApp   :: TypeRep a -> TypeRep b -> TypeRep (a b)
