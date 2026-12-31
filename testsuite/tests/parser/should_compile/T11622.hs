module T11622 where

import Prelude

import Data.Kind (Type)

type family F a where
  F _ = Int :: Type
