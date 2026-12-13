-- trac #2806
-- The fail1 to fail9 bindings of unlifted variables lack an outermost bang;
-- they are matched strictly all the same, and nothing reports them.

{-# LANGUAGE MagicHash, UnboxedTuples, BangPatterns #-}

module Foo where

import Prelude (fromInteger)

import GHC.Base

pass1 = 'a'
    where !_x = 5#

pass2 = 'a'
    where !(I# _x) = 5

pass3 = 'a'
    where !(_b, I# _x) = (True, 5)

pass4 = 'a'
    where !(# _b, I# _x #) = (# True, 5 #)

pass5 = 'a'
    where !(# _b, _x #) = (# True, 5# #)

fail1 = 'a'
    where _x = 5#

fail2 = 'a'
    where (I# _x) = 5

fail3 = 'a'
    where (_b, I# _x) = (True, 5)

fail4 = 'a'
    where (# _b, I# _x #) = (# True, 5 #)

fail5 = 'a'
    where (# _b, _x #) = (# True, 5# #)

fail6 = 'a'
    where (I# !_x) = 5

fail7 = 'a'
    where (_b, !(I# _x)) = (True, 5)

fail8 = 'a'
    where (# _b, !(I# _x) #) = (# True, 5 #)

fail9 = 'a'
    where (# _b, !_x #) = (# True, 5# #)
{-
-- Now in tcfail203a.hs, because it's an error
fail10 = 'a'
    where !(b, ~(c, (I# x))) = (True, (False, 5))
-}
