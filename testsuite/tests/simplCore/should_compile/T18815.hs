module T18815 where

import Prelude (fromInteger)

import Data.Ord (Ord((>)))
import Data.Int (Int)
import Prelude (Num((*)))

loop :: Int -> Int -> (Int, ())
loop x y = go x
  where
    go x = if x > y then (x, ()) else go (x*2)
