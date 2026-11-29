{-# LANGUAGE UnliftedNewtypes #-}
{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE MagicHash #-}

module UnliftedNewtypesConstraintFamily where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type,Constraint)

data family D (a :: Type) :: Constraint
