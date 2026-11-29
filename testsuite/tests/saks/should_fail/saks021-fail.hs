
module SAKS_021 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

type T :: forall k -> forall (xx :: k) -> Type
data T k (x :: hk)
