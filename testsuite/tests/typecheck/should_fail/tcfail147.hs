module Foo1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- Variant: ill-kinded.
class XClass a where
 xFun :: a -> XData

data XData = XCon XClass
