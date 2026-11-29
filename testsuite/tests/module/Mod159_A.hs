module Mod159_A (C(..)) where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a where
  m1 :: a -> Int
  m2 :: a -> Int
  m3 :: a -> Int

instance C Char where
  m1 _ = 1
  m2 _ = 2
  m3 _ = 3


