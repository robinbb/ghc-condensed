module T23686A where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

-- Tests that a single extension is suggested
data family GMap k :: Type -> Type