module T13208 where

import Data.Bool (Bool(True))

f x = let g = \x -> x in g True
