-- Kind error message

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T k = T (k Int)

g :: T Int
g x = x
