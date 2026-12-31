
module SAKS_017 where

import Prelude

import Data.Kind (Type)

type family F a where
  F Bool = Type
  F (_ a) = F a

type family G a where
  G Int = Type

data family T :: F (Maybe Bool) -> t
data instance T (a :: G Int) = MkT a
