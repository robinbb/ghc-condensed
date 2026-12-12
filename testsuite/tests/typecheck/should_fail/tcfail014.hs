module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

f _ = g+1
      where g _ = h+2
                  where h z = z z
