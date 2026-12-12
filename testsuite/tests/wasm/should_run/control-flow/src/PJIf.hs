module PJIf where

import Prelude  -- prelude-imports: no dump; list the names by hand

myIf True  x _ = x
myIf False _ y = y
