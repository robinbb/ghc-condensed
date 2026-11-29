
module SAKS_Fail009 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

type T :: forall j -> j -> Type
data T (k :: Type -> Type) (a :: k)
