module ShouldSucceed where

import Prelude

class Eq1 a where
 deq :: a -> a -> Bool

instance (Eq1 a) => Eq1 [a] where
 deq (a:_) (b:_) = deq a b
 deq _ _ = error "deq: unexpected arguments"

instance Eq1 Int where
 deq _ _ = True

