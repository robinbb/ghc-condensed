-- !!! Class decl can't use pattern bindings
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
class C a where
  x,y :: a
  (x,y) = error "foo"
