module C where

import Data.Int (Int)

import A
import B

panic :: Int -> a
panic x = thing (X (Y x x))
