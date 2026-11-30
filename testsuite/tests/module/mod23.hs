module ShouldFail where
-- !!! Testing duplicate type variables
import Prelude  -- prelude-imports: no dump; list the names by hand

type T a a = Either a a
