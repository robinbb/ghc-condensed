-- A local binding named with an underscore makes nothing in its group
-- used, whether it is strict or lazy: a strict one is evaluated, but its
-- effect belongs in the body (a seq). g1 and g2 are unused.
module UnderscoreUses2 (f1, f2) where

import Prelude (Int, (+), fromInteger)

f1 :: Int -> Int
f1 x = let !_y = g1 x
           g1 z = z + 1
       in x

f2 :: Int -> Int
f2 x = let _y = g2 x
           g2 z = z + 2
       in x
