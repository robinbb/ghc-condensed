module A (f, y) where

import Prelude

import B.C (T(..))

f (T x) = x

y = T 42


