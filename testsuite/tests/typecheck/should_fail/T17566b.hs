{-# LANGUAGE TypeFamilies #-}
module T17566b where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C f where
  type T1 (f :: k1)
  type T2 (f :: k2)
