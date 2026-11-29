module T21959 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data R = R { fld :: Int }

f :: R -> R
f r = r { T21959.fld = 1, fld = 2 }
