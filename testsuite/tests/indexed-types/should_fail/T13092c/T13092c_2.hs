
module T13092c_2 (F) where

import Prelude

import T13092c_1

data X
type instance F (X, _) = Bool
