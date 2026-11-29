module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- !!! this is not legal Haskell 98, but GHC parses it
f = f where g = g where
 h = h
