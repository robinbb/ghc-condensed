-- !!! Empty export lists are legal (and useful.)
module ShouldCompile () where

import Prelude

ng1 _x y = negate y

instance (Num a, Num b) => Num (a,b)
  where
   negate (a,b) = (ng 'c' a, ng1 'c' b)   where  ng _x y = negate y
   (+) = error "+: not implemented"
   (*) = error "*: not implemented"
   abs = error "abs: not implemented"
   signum = error "signum: not implemented"
   fromInteger = error "fromInteger: not implemented"
