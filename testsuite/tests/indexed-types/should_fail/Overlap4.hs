{-# LANGUAGE TypeFamilies #-}

module Overlap4 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type family F a b where
  F Int Int = Bool
  F Bool = Maybe

