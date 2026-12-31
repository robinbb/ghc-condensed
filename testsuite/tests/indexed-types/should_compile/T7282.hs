
module T7282 where

import Prelude

import Data.Kind (Type)

class Foo (xs :: [k]) where
     type Bar xs :: Type

instance Foo '[] where
     type Bar '[] = Int
