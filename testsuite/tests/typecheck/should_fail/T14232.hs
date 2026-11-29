module T14232 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: (String -> a) String -> a
f g s = g s
