module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- !!! A prefix minus and the operators around it

f1 x y = x + -y         -- OK: means  x + (-y)
f2 x y = x * -y         -- OK: means  x * (-y)
f3 x y = -x + y         -- OK: means  (-x) + y
f4 x y = -x*y           -- OK: means  (-x)*y, which has the value of -(x*y)
f5 x y = x >= -y        -- OK: means  x >= (-y)
f6 x y = -x * y^2       -- OK: means  (-x) * (y^2)
f7 x y = (-x) ^ y       -- OK

-- Fails: Haskell 2010 reads the minus as the last operation, another value
g1 x y   = -x ^ y
g2 x y   = x + -x `div` y
g3       = -2 ** 0.5
g4 x y z = -x * y `mod` z   -- (*) does not shield the minus
g5       = -0.0 ** 2
g6 x     = (-x ^)
g7 x y   = (-x * y `mod`)
