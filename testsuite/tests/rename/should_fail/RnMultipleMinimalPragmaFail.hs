module RnMultipleMinimalPragmaFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a where
  {-# MINIMAL m1 | m2 #-}
  m1 :: a
  m2 :: a
  m2 = m1
  m1 = m2
  {-# MINIMAL m1 | m2 #-}
