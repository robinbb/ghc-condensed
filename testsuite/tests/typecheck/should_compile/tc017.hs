module ShouldSucceed where

import Prelude (fromInteger)

import Data.Bool (Bool(False, True))
import Prelude (Num((+)))

v | True = v+1
  | False = v
