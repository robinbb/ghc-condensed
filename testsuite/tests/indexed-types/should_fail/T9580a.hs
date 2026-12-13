{-# LANGUAGE TypeFamilies #-}
module T9580a( Dimensional ) where

import Data.Int (Int)
import Data.Eq (Eq((==)))

import Data.Kind (Type)

data family Dimensional var :: Type -> Type
newtype instance Dimensional Int v = Quantity' v

-- Quantity' stays unexported (the test needs it out of scope); this
-- instance uses it, since an unused name is an error here.
instance Eq v => Eq (Dimensional Int v) where
  Quantity' a == Quantity' b = a == b
