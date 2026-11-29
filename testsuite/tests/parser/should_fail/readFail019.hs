-- !!! cannot close an explicit layout context with a parse error
module ShouldFail where
import Prelude  -- prelude-imports: no dump; list the names by hand
f = let { x = 42 in x
