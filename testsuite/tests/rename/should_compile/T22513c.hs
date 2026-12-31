module T22513c where

import Prelude

f :: Int -> Int 
f a = g a 
  where
    g :: a -> a
    g = id