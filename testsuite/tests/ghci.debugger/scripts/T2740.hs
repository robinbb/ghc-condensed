module Test where

import Prelude

f x y z | x<y       = z
        | otherwise = z*y
