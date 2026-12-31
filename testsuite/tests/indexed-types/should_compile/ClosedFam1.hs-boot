
module ClosedFam1 where

import Prelude

type family Foo b where
  Foo Int = Bool
  Foo [different] = Maybe different