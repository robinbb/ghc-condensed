module T25926 where

import Data.Eq ((==))
import Prelude (fromInteger)
import Prelude (error)

f () 0 = ()
f 'a' _ = ()
f _ _ = error "f: unexpected arguments"
