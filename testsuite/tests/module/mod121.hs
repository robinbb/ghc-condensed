-- !!! (..) importation of partially exported class
-- (test / bug report due to Ross Paterson.)
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Mod121_A(C(..))
f = m2 (1::Int)
