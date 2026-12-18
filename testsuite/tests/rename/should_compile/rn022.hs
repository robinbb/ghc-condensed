-- this is legal, I think (WDP)

module Confused where

import Prelude hiding (otherwise)

otherwise = False

f _ | otherwise = 1
f _ = error "f: unexpected argument"

g otherwise' | otherwise' = 2
g _ = error "g: unexpected argument"
