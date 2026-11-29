-- !!! cannot close a layout context with an explicit close brace
module ShouldFail where
import Prelude  -- prelude-imports: no dump; list the names by hand
f = let x = 42 } in x
