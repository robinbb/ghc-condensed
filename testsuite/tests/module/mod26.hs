module ShouldFail where
-- !!! Testing bogus (or existential) type variables
import Prelude  -- prelude-imports: no dump; list the names by hand

type T a = Either a b
