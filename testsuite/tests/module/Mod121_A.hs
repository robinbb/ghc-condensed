module Mod121_A(C(m1)) where

import Data.Bool (Bool)
import Data.Int (Int)

class C a where
  m1 :: a -> Int
  m2 :: a -> Bool

-- m2 stays unexported, and an unexported, unused top-level name is an error
-- in this compiler, so an instance uses it.
instance C () where
  m1 x = m1 x
  m2 x = m2 x
