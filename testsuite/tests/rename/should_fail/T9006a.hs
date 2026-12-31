module T9006a( T )where

import Prelude

data T = T

-- the constructor stays unexported; this instance uses it (an unused name is an error here).
instance Eq T where
  T == T = True
