module Closure where

import Prelude  -- prelude-imports: no dump; list the names by hand

add :: Int -> [Int] -> [Int]
add x = map (\n -> n + x)
