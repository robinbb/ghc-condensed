module F14 where

import Prelude (fromInteger)

import Data.Ord (Ord((<)))
import Prelude (Num((+)))

f14 n x = if x<n then let v = f14 n (x+1)
                      in \y -> v (x+y)
               else \y -> y
