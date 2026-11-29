module ShouldSucceed where

import Data.Bool (Bool(False, True))
import Prelude (Num((+)))

v | True = v+1
  | False = v
