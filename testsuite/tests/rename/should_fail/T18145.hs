{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE TypeFamilies #-}

module T18145 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type family A :: k
type instance forall. A = Nothing :: Maybe a -- 'a' should be out of scope

class Foo x where
  type B x :: Maybe a
  type forall _x. B _x = Nothing :: Maybe a -- 'a' should be out of scope

instance Foo [x] where
  type forall. B [x] = Nothing :: Maybe a -- 'a' should be out of scope
