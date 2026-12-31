module T23764 where

import Prelude

f :: a `op` b
f = f

g :: (Int, Bool)
g = f @Int @(,) @Bool
