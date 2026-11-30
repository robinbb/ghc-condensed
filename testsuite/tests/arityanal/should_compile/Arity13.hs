module F13 where

import Prelude (fromInteger)

import Data.Ord (Ord((>)))
import Data.Int (Int)
import Prelude (Num((*), (+)))

f13 :: Int -> Int -> Int -> Int
f13 x y = let f13f = if (x>0) then \z -> z x y
                                else \z -> y
              f13h = let v = f13f (*)
                     in \w -> w + v
          in \u -> f13h u

