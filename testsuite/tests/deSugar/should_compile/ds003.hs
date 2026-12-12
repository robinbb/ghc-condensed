-- !!! ds003 -- list, tuple, lazy, as patterns
--
module ShouldCompile where

import Data.Bool (Bool(True))

f []            _y        True  = []
f _x             (_y,_ys) ~_z    = []
f (_x:_x1:_x2:_x3)  ~(_y,_ys)  _z     = []
f _x             _y        True  = []
