module ShouldFail where
import Prelude  -- prelude-imports: no dump; list the names by hand
-- !!! Testing bogus (or existential) type variables
type T a = Either a b
