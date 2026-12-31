
module Overlap2 where

import Prelude

type family F a b where
  F a a = Int
  F _ _ = Bool

g :: F Char Double
g = False

h :: F Double Double
h = -2
