{-# LANGUAGE TypeFamilies #-}

module T23570_aux where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a where
  type T a
  meth :: a -> T a
