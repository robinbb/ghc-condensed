module ShouldSucceed where

import Data.Bool (Bool(True))
import Data.Int (Int)
import Prelude (error)

class Eq1 a where
 deq :: a -> a -> Bool

instance (Eq1 a) => Eq1 [a] where
 deq (a:as) (b:bs) = deq a b
 deq _ _ = error "deq: unexpected arguments"

instance Eq1 Int where
 deq x y = True

