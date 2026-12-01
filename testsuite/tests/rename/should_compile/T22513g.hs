module T22513g where

import Data.Kind
import Prelude (head)  -- in scope on purpose: the warning below is about it

data T k (id::head) (b::k) :: k2 -> head -> Type
_x = head  -- the import above is the test; an unused import is an error
