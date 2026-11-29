module T16114 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T a
instance Eq a => Eq a => Eq (T a) where (==) = undefined
