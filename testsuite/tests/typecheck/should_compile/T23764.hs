module T23764 where

import Data.Bool (Bool)
import Data.Int (Int)

f :: a `op` b
f = f

g :: (Int, Bool)
g = f @Int @(,) @Bool
