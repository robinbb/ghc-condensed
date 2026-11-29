{-# LANGUAGE TypeFamilies #-}
module T13971 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a where
  type T a :: k
  type T a = Int
