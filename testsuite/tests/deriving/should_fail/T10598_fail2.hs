{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE DerivingStrategies #-}
module T10598_fail2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data    A = A Int deriving anyclass Eq
newtype B = B Int deriving newtype  Eq
