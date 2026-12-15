{-# LANGUAGE TypeFamilies #-}

module T2677 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type family A x
type instance A _ = Bool
type instance A Int = Char
