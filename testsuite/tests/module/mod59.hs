-- !!! Malformed pattern (unknown constructor)
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
f K = error "foo"
