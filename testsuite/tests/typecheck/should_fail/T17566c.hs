{-# LANGUAGE TypeFamilies #-}
module T17566c where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

class C2 f z where
  type T2 (f :: k -> Type)
  data D2 (x :: (f :: k -> Type) a)
