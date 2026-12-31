
module Overlap11 where

import Prelude

type family F a b where
  F a a = Int
  F _ b = b

g :: a -> F a Int
g _x = (5 :: Int)




