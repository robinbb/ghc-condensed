-- !!! Illegal ! in expression
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
f x = x !1
