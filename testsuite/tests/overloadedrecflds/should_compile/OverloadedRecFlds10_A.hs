module OverloadedRecFlds10_A where

import Prelude

data family F a
data instance F Int = MkFInt { foo :: Int }
