
module T6044 where

import Prelude

type family Foo (a :: k) :: Maybe k
type instance Foo a = Just a
