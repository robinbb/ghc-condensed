
module Simple18 where

import Prelude

type family F a

type instance F Int = [Int]

foo :: F Int
foo = [1]