module T22513d where

import Prelude

f (Just (x :: id) :: Maybe id) = x
f _ = error "f: unexpected argument"
_x = id  -- the import above is the test; an unused import is an error
