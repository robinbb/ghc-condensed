module T22513g where

import Data.Kind
import Prelude (length)

data T k (id::length) (b::k) :: k2 -> length -> Type
_x = length  -- the import above is the test; an unused import is an error
