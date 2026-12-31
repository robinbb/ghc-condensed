module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- !!! a parenthesised lhs must have at least one parameter
(a # b) = a
