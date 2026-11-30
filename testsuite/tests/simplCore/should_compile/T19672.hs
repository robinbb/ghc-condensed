module Foo where

import Prelude (fromInteger)

import Data.List (map)
import Data.Bool (Bool(True))
import Data.Int (Int)

wimwam :: [a] -> Int -> Int
wimwam []     x = x
wimwam (y:ys) x = wimwam ys 0

bar xs = map (wimwam [True]) xs
