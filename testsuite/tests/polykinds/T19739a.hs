module Bug where

import Data.Kind
import Data.Proxy

type T :: Type -> Constraint
class T a where
  f :: Proxy a
