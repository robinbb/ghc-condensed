
module T6060 where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo = do let bad = [True | x <- [] | y <- []]
