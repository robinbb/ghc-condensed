
module Foo where

import Prelude  -- prelude-imports: no dump; list the names by hand

class Wob a b where
   to :: a -> b
   from :: b -> a

foo x = [x, to (from x)]
-- Ambiguous type:  Wob a0 b => b -> [b]
-- Should be rejected
