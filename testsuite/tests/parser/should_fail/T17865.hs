module T17865 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T = 'MkT

data T' = ' MkT'

data I a b = a ':> b

data I' a b = a ' :>$ b
