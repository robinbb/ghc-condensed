module Mod123_A (f1) where

import Data.Eq (Eq((==)))
import Data.Int (Int)

data T = MkT { f1 :: Int }

-- MkT stays unexported; this instance uses it (an unused name is an error here).
instance Eq T where
  MkT a == MkT b = a == b
