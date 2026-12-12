{-# LANGUAGE QuantifiedConstraints #-}

module T26116 where

import Prelude (fromInteger)
import Prelude (error)

import Data.Bool (Bool(True), otherwise)
import Data.Eq (Eq((==)))
import Data.Int (Int)

data T a = MkT a

instance Eq (T a) where
    _x == _ = True

class (forall b. Eq (T b)) => D a where { dop :: a -> a }

class C f a where { op1,op2 :: f a -> Int ; op2 = error "op2: not implemented" }

instance (Eq (f a), D a) => C f a where
    op1 x | x==x      = 3
          | otherwise = 4
    {-# SPECIALISE instance D a => C T a #-}
