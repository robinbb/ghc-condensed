-- These crashed GHC 6.4.2

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

_ `op1` _ = True
op1 _ = False

op2 _ = False
_ `op2` _ = True
