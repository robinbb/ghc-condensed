{-# LANGUAGE TypeFamilies #-}
module T13971b where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

class C (a :: j) where
  type T (a :: j) (b :: k)
  type T (a :: k) (b :: k) = k
