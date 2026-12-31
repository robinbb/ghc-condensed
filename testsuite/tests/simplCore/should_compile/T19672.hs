module Foo where

import Prelude

wimwam :: [a] -> Int -> Int
wimwam []     x = x
wimwam (_:ys) _ = wimwam ys 0

bar xs = map (wimwam [True]) xs
