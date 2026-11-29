{-# LANGUAGE TypeFamilies #-}
module T14904a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

type F :: (forall a. g a) -> Type
type family F f :: Type where
  F (f :: forall a. g a) = Int
