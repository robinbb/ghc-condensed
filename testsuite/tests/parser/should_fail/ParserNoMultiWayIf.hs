module ParserNoMultiWayIf where

import Prelude  -- prelude-imports: no dump; list the names by hand

x = 123
y = if | x < 0     -> -1
       | x == 0    -> 0
       | otherwise -> 1

