{-# LANGUAGE GADTs #-}

module SAKS_Fail011 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

type G :: Type -> Type
data G where
  MkG :: a -> G a
