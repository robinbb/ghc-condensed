
module Overlap1 where

import Prelude

type family F a where
  F Int = Int
  F _ = Bool

g :: F Int
g = 5

h :: F Char
h = False
