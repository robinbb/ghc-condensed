{-# LANGUAGE TypeFamilies #-}

module Overlap7 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type family F a b where
  F Int a = Int
  F a b = Bool
type instance F a Int = Int

