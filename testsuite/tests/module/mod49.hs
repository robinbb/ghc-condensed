-- !!! Default decl for non-method
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
class C a where
  x :: a
  y = error "foo"
