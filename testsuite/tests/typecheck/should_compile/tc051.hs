{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}

module ShouldSucceed where

import Data.Bool (Bool(True))
import Data.Int (Int)

class Eq' a where
 doubleeq :: a -> a -> Bool

class (Eq' a) => Ord' a where
 lt :: a -> a -> Bool

instance Eq' Int where
 doubleeq _ _ = True

instance (Eq' a) => Eq' [a] where
 doubleeq _ _ = True

instance Ord' Int where
 lt _ _ = True

{-
class (Ord a) => Ix a where
 range :: (a,a) -> [a]

instance Ix Int where
 range (x,y) = [x,y]
-}






