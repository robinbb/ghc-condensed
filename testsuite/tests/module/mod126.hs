-- !!! hiding an entity T (where T is both a class and a dcon.)
module M where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Mod126_A hiding (T)

--x :: T
x = T
