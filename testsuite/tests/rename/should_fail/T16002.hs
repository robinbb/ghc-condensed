{-# LANGUAGE TypeFamilies #-}
module T16002 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

data A
type family B (x :: Type) :: Type where
  A x = x
