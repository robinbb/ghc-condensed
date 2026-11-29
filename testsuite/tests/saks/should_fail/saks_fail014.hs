{-# LANGUAGE TypeFamilies #-}

module SAKS_Fail014 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

type T :: forall k. k
type family T :: forall j. j where
  T = Maybe
  T = Integer
