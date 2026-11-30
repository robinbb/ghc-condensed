module T15730b where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Prelude  -- prelude-imports: no dump; list the names by hand

(.!) :: (a, a) -> Bool -> a
a .! True = fst a
a .! False = snd a

t :: Bool -> Integer
t x = (5,6) .! {-# SCC a1 #-} {-# SCC a2 #-} x :: Integer
