module T22513c where

import Data.Function (id)
import Data.Int (Int)

f :: Int -> Int 
f a = g a 
  where
    g :: a -> a
    g = id