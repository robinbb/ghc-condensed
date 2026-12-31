module Mod172_C( f,g ) where

import Prelude

class A a where f :: a
data R = R { g :: Int }

-- R's constructor stays unexported; this instance uses it (an unused name is an error here).
instance Eq R where
  R a == R b = a == b
