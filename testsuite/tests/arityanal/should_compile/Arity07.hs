module F7 where

import Prelude (fromInteger)

import Prelude (Num((+)))

f7f = \x -> x
f7g = \z -> \y -> z+y
f7 = f7f f7g 2 3
