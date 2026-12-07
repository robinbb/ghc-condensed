module ShouldSucceed where

import Data.Eq (Eq((==)))
import Prelude (Num(fromInteger))
import Prelude (error)

f (x:xs) = if (x == (fromInteger 2)) then xs else []
f _ = error "f: unexpected argument"
