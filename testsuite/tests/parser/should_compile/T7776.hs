
module T7776 where

import Data.Int (Int)
import Prelude (Num((+)))

f :: Int -> Int -> Int
f x y = let a ~# b = a + b
        in x ~# y
