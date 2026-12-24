module T3540 where

import Prelude  -- prelude-imports: no dump; list the names by hand
import GHC.Stack (HasCallStack)

thing ::  (a~Int)
thing = undefined

thing1 ::  Int -> (a~Int)
thing1 = undefined

thing2 ::  (a~Int) -> Int
thing2 = undefined

thing3 :: HasCallStack -> Int
thing3 = undefined

thing4:: (Eq a) -> Int
thing4 = undefined