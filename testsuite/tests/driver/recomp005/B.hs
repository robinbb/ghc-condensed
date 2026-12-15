module B where

import Prelude (fromInteger)

import Data.Int (Int)
import Prelude (Num((*)))

g :: Int -> Int
g x = x * 2
{-# NOINLINE [1] g #-}
