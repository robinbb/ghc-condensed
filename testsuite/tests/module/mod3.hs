-- !!! Exporting "constructor" of a type synonym
module M(T(K1)) where
import Prelude  -- prelude-imports: no dump; list the names by hand
type T = T'
data T' = K1