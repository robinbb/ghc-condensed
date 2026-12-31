
module Overlap9 where

import Prelude

type family F a where
  F Int = Bool
  F _   = Int

g :: Show a => a -> F a
g x = length (show x)



