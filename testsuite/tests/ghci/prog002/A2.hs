module A where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Eq (Eq)
import Data.Int (Int)
import Prelude (Float, Num((+)))

data T = A Int | B Float deriving Eq

f :: Int -> Int
f x = x + 3
