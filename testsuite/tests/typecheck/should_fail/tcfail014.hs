module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

f x = g+1
      where g y = h+2
                  where h z = z z
