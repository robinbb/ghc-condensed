module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo :: IO (Num a => a -> a)
foo = error "urk"

-- baz :: (Num a => a -> a) -> Int
-- baz = error "urk"
