module A where

import Prelude

data F a b = F { x :: !Int, y :: !(Float,Float), z :: !(a,b) }
