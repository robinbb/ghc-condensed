module ShouldSucceed where

import Data.Bool (Bool(False, True))
import Data.Int (Int)
import Prelude (error)

class Eq2 a where
 deq :: a -> a -> Bool

instance (Eq2 a) => Eq2 [a] where
 deq (a:as) (b:bs) = if (deq a b) then (deq as bs) else False
 deq _ _ = error "deq: unexpected arguments"


instance Eq2 Int where
 deq x y = True

