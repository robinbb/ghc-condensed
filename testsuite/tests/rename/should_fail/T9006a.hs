module T9006a( T )where

import Data.Bool (Bool(True))
import Data.Eq (Eq((==)))

data T = T

-- the constructor stays unexported; this instance uses it (an unused name is an error here).
instance Eq T where
  T == T = True
