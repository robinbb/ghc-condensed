module RnDefaultSigFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a where
  m :: a
  default m :: Num a => a
  m = 0
