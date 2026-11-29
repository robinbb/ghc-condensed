module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- !!! Ambiguous constraint in type signature

f :: Eq a => Int -> Int
f x = x
