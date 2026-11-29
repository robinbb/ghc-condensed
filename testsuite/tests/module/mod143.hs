-- !!! Conflicting re-exportation of tycon
module M (module M, module Mod143_A) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Mod143_A

data Foo = Baz

