module ShouldFail where
import Prelude  -- prelude-imports: no dump; list the names by hand
-- !!! Testing duplicate type variables
type T a a = Either a a
