module ShouldSucceed where

import Prelude

f (x:xs) = if (x == (fromInteger 2)) then xs else []
f _ = error "f: unexpected argument"
