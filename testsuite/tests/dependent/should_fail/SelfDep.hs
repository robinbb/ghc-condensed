
module SelfDep where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

data T :: T -> Type
