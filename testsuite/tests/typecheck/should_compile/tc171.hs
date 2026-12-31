
-- Data types with no constructors

module ShouldCompile where

import Prelude

data S
data T a

f :: [T a] -> Int
f xs = length xs


