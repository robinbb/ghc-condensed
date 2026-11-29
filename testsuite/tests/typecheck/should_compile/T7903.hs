{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}

module T7903 where

import Data.Eq (Eq)
import Data.Ord (Ord)

import Data.Kind (Type)

instance Eq (((->) a :: Type -> Type) b)
instance (Ord b) => Ord (((->) a) b)
