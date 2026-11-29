module Type where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Unbound.Generics.LocallyNameless (Name)
import Data.Typeable

data TType

type TyName = Name TType

instance Typeable TType
