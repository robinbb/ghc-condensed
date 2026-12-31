
module T19107 where

import Prelude

data T a where
  MkT :: Show a => [a] -> T a

f (MkT x) = show x
