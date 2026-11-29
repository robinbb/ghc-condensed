
module T23010_fail where

import Prelude  -- prelude-imports: no dump; list the names by hand

import T23010_fail_aux ( X )
data A = MkA { fld :: A, other :: X }
data B = MkB { fld :: B }
