module A (f, y) where

import Prelude (fromInteger)

import B.C (T(..))

f (T x) = x

y = T 42


