
-- Data types with no constructors

module ShouldCompile where

import Data.List (length)
import Data.Int (Int)

data S
data T a

f :: [T a] -> Int
f xs = length xs


