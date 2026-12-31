
module T8707 where

import Prelude

import Data.Kind

data family SingDF (a :: (k, k2 -> Type))
data Ctor :: k -> Type

data instance SingDF (_ :: (Bool, Bool -> Type)) where
  SFalse :: SingDF '(False, Ctor)
