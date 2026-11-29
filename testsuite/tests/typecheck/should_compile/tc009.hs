module ShouldSucceed where

import Data.Bool (Bool(False, True))
import Prelude (Num((+)))

o (True,x) = x
o (False,y) = y+1
