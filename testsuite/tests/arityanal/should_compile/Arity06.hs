module F6 where

import Prelude (fromInteger)

import Prelude (Num((+)))

f6f = \h -> \x -> h x 0
f6t = \y -> \z -> y + z
f6 = f6f f6t 3
