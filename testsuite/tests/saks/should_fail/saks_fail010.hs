
module SAKS_Fail010 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

type T :: Type -> Type
data T = MkT Int
