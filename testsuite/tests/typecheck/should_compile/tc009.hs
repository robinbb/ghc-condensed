module ShouldSucceed where

import Prelude (fromInteger)

import Data.Bool (Bool(False, True))
import Prelude (Num((+)))

o (True,x) = x
o (False,y) = y+1
