-- !!! no type variable on a context
-- !!! reported by Sigbjorn Finne

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

moby :: Num => Int -> a -> Int
moby x y = x+y
