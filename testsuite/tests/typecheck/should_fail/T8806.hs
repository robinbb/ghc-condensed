-- #8806

module T8806 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: Int => Int
f x = x + 1

g :: (Int => Show a) => Int
g = undefined
