
-- !!! Illegal conflicting parallel bindings

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

xys = [ () | let a = 13 | let a = 17 ]
