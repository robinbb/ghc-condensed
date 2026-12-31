-- !!! Guard on a tuple pattern, broke 4.01 due to the
-- !!! special handling of unboxed tuples in desugarer.
module ShouldCompile where

import Prelude

f :: Int -> (Int,Int)
f x = 
  case f x of
    (a,_) | a > 0 -> f (x-1)
    _ -> error "f: unexpected value"
