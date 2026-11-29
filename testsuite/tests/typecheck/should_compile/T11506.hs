{-# LANGUAGE ExistentialQuantification,
             TypeFamilies #-}

module T11506 where

import Data.Bool (Bool(True))
import Data.Function (const)
import Prelude (undefined)

import Data.Proxy
import Data.Kind

type family ProxyType where ProxyType = (Proxy :: Type -> Type)

data T = forall a. MkT (ProxyType a)

foo (MkT (_ :: Proxy a)) = const True (undefined :: a)
