module T22513b where 

import Prelude (fromInteger)

import Prelude (id, Int)

f :: id -> Int
f _ = 10
_x = id  -- the import above is the test; an unused import is an error
