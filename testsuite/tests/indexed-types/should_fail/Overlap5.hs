{-# LANGUAGE TypeFamilies #-}

module Overlap5 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type family G a
type family F a where
  F Int = Bool
  G Int = Char
  F a = Int