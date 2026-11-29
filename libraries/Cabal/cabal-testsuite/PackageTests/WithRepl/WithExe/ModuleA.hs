module ModuleA where

import Prelude  -- prelude-imports: no dump; list the names by hand

add :: Num a => a -> a -> a
add x y = x + y
