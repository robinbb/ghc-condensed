-- !!! Conflicting re-exportation of var
module M (module M, module Mod142_A) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Mod142_A

x = 'x'
