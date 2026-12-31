
module Overlap10 where

import Prelude

type family F a b where
  F a a = Int
  F _ b = b

g :: a -> F a Bool
g _x = False




