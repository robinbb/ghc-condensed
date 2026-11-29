module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- !!! Section with a bad precedence

f x y = (x:y:)

-- GHC 4.04 (as released) let this by, but it's a precedence error.
