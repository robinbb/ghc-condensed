-- !!! Class decl clashes with type decl
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
type C = Int
class C a where f :: a
