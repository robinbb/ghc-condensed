-- Test #4042

module T4042 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: A -> A
f
-- The above line is a naked Template Haskell splice
-- When compiling without -XTemplateHaskell we don't
-- want a confusing error message saying "A is not in scope"

data A = A

