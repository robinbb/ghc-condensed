module Ghci025C (f, g, h) where

import Prelude (fromInteger)

import Data.Int (Int)
import Prelude (Integral(div), Num((+)))

import Ghci025D

g x = f x + 1

h x = x `div` 2

data C = C {x :: Int}
