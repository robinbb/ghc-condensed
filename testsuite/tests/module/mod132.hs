-- !!! dcon hiding (in the presence of identically named tycon.)
-- (test contributed by Ross Paterson.)
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Mod132_B

foo = Foo
