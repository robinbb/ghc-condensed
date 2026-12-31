module T22513b where 

import Prelude

f :: id -> Int
f _ = 10
_x = id  -- the import above is the test; an unused import is an error
