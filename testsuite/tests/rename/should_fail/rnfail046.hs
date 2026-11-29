-- Qualified name in binding position
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Test = Map.Map Int Int
