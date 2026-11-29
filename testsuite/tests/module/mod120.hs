-- !!! (..) importation of partially exported types
-- (test / bug report due to Ross Paterson.)
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Mod120_A(T(..))
f = Foo
