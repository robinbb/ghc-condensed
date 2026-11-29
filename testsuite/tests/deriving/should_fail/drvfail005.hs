module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Test a = T a 
  deriving( Show a, Read )
