module F11 where

import Data.Eq ((==))
import Prelude (fromInteger)

import Prelude (Num((+), (-)))

fib 0 = 1
fib 1 = 1
fib n = fib (n-1) + fib (n-2)

f11f = \_z -> let x = fib 1000
             in \y -> x+y

f11 = (f11f 5 6, f11f 7 8)
