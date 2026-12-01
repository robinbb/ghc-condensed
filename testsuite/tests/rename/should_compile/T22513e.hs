module T22513e where

import Prelude (id)  -- in scope on purpose: the warning below is about it

data T (a :: id) = MkT
_x = id  -- the import above is the test; an unused import is an error
