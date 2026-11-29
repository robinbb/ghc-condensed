-- !!! Using pattern syntax on RHS
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: Int -> Int
f x = _

g :: Int -> Int
g x = 2 + 2@_

