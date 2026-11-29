module Ghci025D where

import Data.Eq (Eq)
import Data.Int (Int)
import Prelude (Float, Num((+)))

data T = A Int | B Float deriving Eq

f x = x + x
