-- !!! (..) importation of partially exported types
-- (test / bug report due to Ross Paterson.)
-- An error in this compiler: T(..) of an abstract T brings nothing along.
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Mod120_A(T(..))
f = Foo
