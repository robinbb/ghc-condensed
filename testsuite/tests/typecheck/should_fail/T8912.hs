module T8912 where

import Prelude  -- prelude-imports: no dump; list the names by hand
import GHC.Stack (HasCallStack)

class C a where
  toInt :: a -> Int

instance HasCallStack => C [a] where
  toInt _ = 0

test :: Int
test = toInt "Hello, world"
