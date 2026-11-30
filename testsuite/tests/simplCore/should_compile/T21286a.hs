{-# OPTIONS_GHC -fexpose-all-unfoldings #-}

module T21286a( f ) where

import Prelude (fromInteger)

import Data.Bool (otherwise)
import Data.Eq (Eq((==)))
import Prelude (Num((+), (-)))

f :: (Eq a, Num a) => a -> a
f x = g 20 x + 1

g :: (Eq a, Num a) => a -> a -> a
g n x | n + 1 == 0 = 0
      | otherwise  = x + g (n-1) x
