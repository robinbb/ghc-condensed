
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

bar :: Num (forall a. a) => Int -> Int
bar = error "urk"

