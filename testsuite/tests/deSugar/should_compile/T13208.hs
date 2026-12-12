module T13208 where

import Data.Bool (Bool(True))

f _x = let g = \x -> x in g True
