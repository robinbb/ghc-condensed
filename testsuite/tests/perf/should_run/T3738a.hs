
module T3738a where

import Prelude (fromInteger)

import Data.List (map, repeat)
import Prelude (Num((+)))

{-# INLINE foo #-}
foo :: Num a => a -> [a]
foo x = map (+ 1) (repeat x)
