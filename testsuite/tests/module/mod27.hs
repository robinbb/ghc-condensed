module ShouldFail where
import Prelude  -- prelude-imports: no dump; list the names by hand
-- !!! Testing recursive type synonyms
type T1 = (Int,T2)
type T2 = (Int,T1)
