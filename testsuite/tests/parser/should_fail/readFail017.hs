module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- GHC < 5.01 used to get the line number wrong.
f (f f) = f

g = g
