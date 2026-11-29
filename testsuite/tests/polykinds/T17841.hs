
module T17841 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data Proxy a = Proxy

type Foo :: k -> Constraint
class Foo t where foo :: Proxy (a :: t)
