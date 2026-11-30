module T8124 where

import Prelude (fromInteger)

import Data.Int (Int)
import Prelude (Num((+)))

f :: Int -> Int
f x = x + 1

foreign export ccall "f" f :: Int -> Int
