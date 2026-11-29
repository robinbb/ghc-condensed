-- Test for #2414
-- Should provoke an occurs-check error

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

unfoldr :: (b -> Maybe (Bool, b)) -> Bool
unfoldr = unfoldr

f = unfoldr Just
