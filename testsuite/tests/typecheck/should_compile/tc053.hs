module ShouldSucceed where

import Prelude (fromInteger)
import Prelude (error)

import Data.Bool (Bool(False, True))
import Data.Int (Int)

class Eq' a where
 deq :: a -> a -> Bool

instance Eq' Int where
 deq x y = True

instance (Eq' a) => Eq' [a] where
 deq (a:as) (b:bs) = if (deq a b) then (deq as bs) else False
 deq _ _ = error "deq: unexpected arguments"

f x = deq x [1]
