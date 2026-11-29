{-# LANGUAGE TypeFamilies #-}

module T11136 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a where
  type D a
  type instance D a x = x
