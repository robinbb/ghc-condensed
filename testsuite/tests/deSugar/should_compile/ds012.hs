-- !!! ds012 -- simple Integer arithmetic
--
module ShouldCompile where

import Prelude (fromInteger)

import Prelude (Num((*), (+), (-)))

f _ = 1 + 2 - 3 + 4 * 5

g x = x + (f x)

h _ = 111111111111111111111111111111111111111111111111111111111111
    + 222222222222222222222222222222222222222222222222222222222222
