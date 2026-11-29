module Misplaced where

import Prelude  -- prelude-imports: no dump; list the names by hand

instance Eq (T a)
{-# SPECIALISE instance Eq (T Int) #-}
 -- A mis-placed signature

data T a = T a



