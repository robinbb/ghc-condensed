module Mod147_A(D) where

import Data.Eq (Eq((==)))
import Data.Int (Int)

data D = D Int

-- D's constructor stays unexported; this instance uses it (an unused name is an error here).
instance Eq D where
  D a == D b = a == b
