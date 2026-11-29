module A where

import Data.Int (Int)
import Prelude (Float)

data F a b = F { x :: !Int, y :: !(Float,Float), z :: !(a,b) }
