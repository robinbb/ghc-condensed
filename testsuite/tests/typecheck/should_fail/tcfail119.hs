-- Gave a nasty
--      tcLookupGlobal: `FunnyError.$dmb' is not in scope
-- failure in GHC 6.2, because the type-checking of
-- the default method didn't recover.

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

class A x where
   a :: x -> ()
   b :: x -> Bool -> ()
   b _x "Foo" = () -- deliberate type error

instance A Int where
   a _ = ()
