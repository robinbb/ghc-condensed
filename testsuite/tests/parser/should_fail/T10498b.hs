module T10498b where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- ghc-7.10 would show the unhelpful error message:
--
-- T10498b.hs:7:5: parse error in if statement: naked if statement

f = if module then True else False
