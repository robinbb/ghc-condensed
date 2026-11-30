module ShouldFail where
-- !!! Testing recursive type synonyms
import Prelude  -- prelude-imports: no dump; list the names by hand

type T1 = (Int,T2)
type T2 = (Int,T1)
