module T25926 where

import Prelude

f () 0 = ()
f 'a' _ = ()
f _ _ = error "f: unexpected arguments"
