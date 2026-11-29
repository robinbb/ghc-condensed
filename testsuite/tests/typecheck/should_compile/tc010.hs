module ShouldSucceed where

import Data.Bool (Bool(True))
import Prelude (Num((+)))

p = [(y+2,True) | y <- [1,2]]
