module ShouldSucceed where

import Data.Bool (Bool(False, True))
import Data.Int (Int)
import Prelude (error)

class Eq1 a where
 deq :: a -> a -> Bool

instance Eq1 Int where
 deq _ _ = True

instance (Eq1 a) => Eq1 [a] where
 deq (a:as) (b:bs) = if (deq a b) then (deq as bs) else False
 deq _ _ = error "deq: unexpected arguments"

f x (_:ys) = deq x ys
f _ _ = error "f: unexpected arguments"
