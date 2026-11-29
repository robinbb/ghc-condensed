module Test where

import Data.Bool (otherwise)
import Data.Ord (Ord((<)))
import Prelude (Num((*)))

f x y z | x<y       = z
        | otherwise = z*y
