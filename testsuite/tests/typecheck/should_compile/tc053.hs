module ShouldSucceed where

import Prelude

class Eq' a where
 deq :: a -> a -> Bool

instance Eq' Int where
 deq _ _ = True

instance (Eq' a) => Eq' [a] where
 deq (a:as) (b:bs) = if (deq a b) then (deq as bs) else False
 deq _ _ = error "deq: unexpected arguments"

f x = deq x [1]
