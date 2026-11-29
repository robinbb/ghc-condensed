-- !!! Undefined qualified variable in expression
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
f x = Prelude.meplicate x
