
module ClosedFam1 where

import Prelude

import ClosedFam1a ()
type family Foo a where
  Foo Int = Bool
  Foo [a] = Maybe a
