module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

c (x:_) = x
c z = z
