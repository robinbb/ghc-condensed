
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo :: [forall a. a] -> Int
foo = error "urk"

