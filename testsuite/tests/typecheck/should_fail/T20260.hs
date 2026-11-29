{-# LANGUAGE TypeFamilies #-}
module T20260 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

data Bar

type Foo :: Type
type family Foo where
  Bar = ()
