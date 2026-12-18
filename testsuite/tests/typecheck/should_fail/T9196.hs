module T9196 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: (forall b. Eq b) => a -> a
f x = x

g :: (Eq a => Ord a) => a -> a
g x = x
