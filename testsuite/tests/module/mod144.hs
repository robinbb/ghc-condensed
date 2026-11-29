-- !!! Conflicting re-exportation of dcon
module M (module Mod144_A,module M) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Mod144_A

data Foo1 = Bar

