{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}

module T7903 where

import Prelude (error)
import Data.Eq (Eq((==)))
import Data.Ord (Ord(compare))

import Data.Kind (Type)

instance Eq (((->) a :: Type -> Type) b) where
  (==) = error "==: not implemented"
instance (Ord b) => Ord (((->) a) b) where
  compare = error "compare: not implemented"
