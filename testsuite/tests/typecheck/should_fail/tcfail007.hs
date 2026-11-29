module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

n x | True = x+1
    | False = True
