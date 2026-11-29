-- !!! Exporting unknown constructor
module M(T(K1,K2)) where
import Prelude  -- prelude-imports: no dump; list the names by hand
data T = K1
