-- !!! hiding an entity T (where T is both a type and a dcon.)
module M where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Mod124_A hiding (T)

x :: T
x = undefined
