-- !!! Malformed pattern (arity)
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
f (Left) = error "foo"
