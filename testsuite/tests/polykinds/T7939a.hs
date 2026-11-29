{-# LANGUAGE TypeFamilies #-}

module T7939a where

import Prelude  -- prelude-imports: no dump; list the names by hand

type family F a where
  F Int = Bool
  F Maybe = Char
