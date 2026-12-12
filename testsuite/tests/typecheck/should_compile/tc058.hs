{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}

module ShouldSucceed where

import Prelude (fromInteger)

import Data.Bool (Bool(True))
import Data.Int (Int)

class Eq2 a where
 doubleeq :: a -> a -> Bool

class (Eq2 a) => Ord2 a where
 lt :: a -> a -> Bool

instance Eq2 Int where
 doubleeq _ _ = True

instance Ord2 Int where
 lt _ _ = True

instance (Eq2 a,Ord2 a) => Eq2 [a] where
 doubleeq _ _ = True

f x _ = doubleeq x [1] 
