-- !!! Check that not supplying bindings for strict fields
-- !!! is flagged as being incorrect.
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data F
 = F { x :: Int, y :: !Int }

z :: F
z = F { x = 2 }

