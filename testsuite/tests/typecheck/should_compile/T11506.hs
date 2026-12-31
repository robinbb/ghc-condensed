
module T11506 where

import Prelude

import Data.Proxy
import Data.Kind

type family ProxyType where ProxyType = (Proxy :: Type -> Type)

data T = forall a. MkT (ProxyType a)

foo (MkT (_ :: Proxy a)) = const True (undefined :: a)
