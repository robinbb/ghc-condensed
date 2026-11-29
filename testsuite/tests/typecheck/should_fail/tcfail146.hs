module Foo1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- Variant: class used as data
class SClass a where
 sFun :: a -> SData a

data SData a = SCon (SClass a)
