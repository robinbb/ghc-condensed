
module ExplicitSpecificity5 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a where

instance forall {a} {b}. C (Either a b) where

