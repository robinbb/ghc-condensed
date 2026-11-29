module ShouldSucceed where

import Data.Eq (Eq((==)))
import Prelude (Num(fromInteger))

f (x:xs) = if (x == (fromInteger 2)) then xs else []
