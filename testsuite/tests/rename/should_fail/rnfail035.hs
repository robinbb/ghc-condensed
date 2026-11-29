-- !!! can't name a constructor in an export list
module ShouldFail ( C ) where
import Prelude  -- prelude-imports: no dump; list the names by hand
data T = C
