module Lib where

import Prelude (fromInteger)

import Data.Bool (Bool(True))
import Data.Eq (Eq((==)))
import Data.Ord (Ord((<), (>)))
import Data.Int (Int)

foo :: Int -> Bool
foo i
  | i < 0 = True
  | i == 0 = True
  | i > 0 = True

