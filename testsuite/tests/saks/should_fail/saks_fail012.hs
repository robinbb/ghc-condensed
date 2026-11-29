
module SAKS_Fail012 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type, Constraint)

type C :: Type -> Type -> Constraint
class C a where
