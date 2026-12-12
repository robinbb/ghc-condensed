module ShouldSucceed where

import Prelude (fromInteger)

import Data.Bool (Bool(False, True), otherwise)
import Data.Int (Int)

class Eq' a where
 doubleeq :: a -> a -> Bool

class (Eq' a) => Ord' a where
 lt :: a -> a -> Bool

instance Eq' Int where
 doubleeq _ _ = True

instance Ord' Int where
 lt _ _ = True

f x _ | lt x 1 = True
      | otherwise = False
