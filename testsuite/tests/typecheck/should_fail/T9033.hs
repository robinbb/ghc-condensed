module T9030 where

import Data.Bool (Bool)
import Prelude (Integral, (^))

bad :: Bool
bad = ()

square :: Integral i => i -> i
square x = x^2
