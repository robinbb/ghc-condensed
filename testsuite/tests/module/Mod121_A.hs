module Mod121_A(C(m1)) where

import Data.Bool (Bool)
import Data.Int (Int)

class C a where
  m1 :: a -> Int
  m2 :: a -> Bool
