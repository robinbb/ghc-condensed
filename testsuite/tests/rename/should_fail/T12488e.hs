{-# LANGUAGE TypeFamilies #-}
module T12488e
  ( C (data A)
  , D (data (+++))
  ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a where
  type A a

class D a where
  type (+++) a