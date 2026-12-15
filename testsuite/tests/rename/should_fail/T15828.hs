{-# LANGUAGE TypeFamilies #-}

module T15828 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a where
  type T a b

instance C (Maybe a) where
  type forall _a b. T (Maybe _a) b = b
