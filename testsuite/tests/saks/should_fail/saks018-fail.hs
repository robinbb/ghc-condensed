
module SAKS_018 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

type T :: forall k -> k -> Type
data T k (x :: hk)
