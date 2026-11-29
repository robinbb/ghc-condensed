{-# LANGUAGE TypeFamilies #-}
module T16116b where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a where
  type F a
instance C [a] where
  type F [a] = b
