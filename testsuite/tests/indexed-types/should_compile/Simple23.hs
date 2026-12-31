
module ShouldCompile where

import Prelude

plus :: (a ~ (Int -> Int)) => Int -> a
plus x y = x + y
