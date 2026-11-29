
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo = let
    x = (1, 2
    y = 3
  in
  fst x + y

