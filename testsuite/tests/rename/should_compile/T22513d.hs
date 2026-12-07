module T22513d where

import Data.Maybe (Maybe(Just))
import Prelude (id)  -- in scope on purpose: the warning below is about it
import Prelude (error)

f (Just (x :: id) :: Maybe id) = x
f _ = error "f: unexpected argument"
_x = id  -- the import above is the test; an unused import is an error
