-- re-exporting m2 outside of C(..)
module Mod115_A( C(m1), m2) where

import Prelude (fromInteger)

import Data.Bool (Bool(True))
import Data.Int (Int)

class C a where
  m1 :: a -> Int
  m2 :: a -> Bool

instance C Int where
  m1 _ = 1
  m2 _ = True

