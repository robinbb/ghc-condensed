module T16326_Fail8 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a
data Blah a
instance forall a -> C (Blah a)
