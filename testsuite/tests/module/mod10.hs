-- !!! Exporting non-existent datatype transparently
module M(T(K1)) where
import Prelude  -- prelude-imports: no dump; list the names by hand
x = 'a' -- dummy definition to get round a separate bug
