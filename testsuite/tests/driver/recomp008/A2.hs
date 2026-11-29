module A (T,t) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Bool (Bool(False))
import Data.Eq (Eq((==)))

data T = T
t = T

instance Eq T where
  t1 == t2 = False

