-- !!! instances of functions
--
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data NUM = ONE | TWO

class EQ a where
        (===) :: a -> a -> Bool

class ORD a where
        (<<) :: a -> a -> Bool
        _a << _b = True

instance EQ (a -> b) where
        _f === _ = True

instance ORD (a -> b)

f = (<<) === (<<)
--f :: (EQ a,Num a) => a -> a -> Bool


{-
instance EQ NUM where
--      a /= b = False
        a === b = True
--      a /= b = False

-}
