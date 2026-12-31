module HyperStrUse where

import Prelude

f :: (Int, Int) -> Bool -> Int
f (x,_) True = error (show x)
f (x,_) False = x +1
