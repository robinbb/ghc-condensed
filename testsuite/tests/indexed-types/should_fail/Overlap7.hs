{-# LANGUAGE TypeFamilies #-}

module Overlap7 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type family F a b where
  F Int _ = Int
  F _ _ = Bool
type instance F _ Int = Int

