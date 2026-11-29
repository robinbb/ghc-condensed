
module T15881a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data A n (a :: n) :: a -> Type
