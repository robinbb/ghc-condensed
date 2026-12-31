
module T8469a (F) where

import Prelude

type family F a
type instance F Int = Bool
