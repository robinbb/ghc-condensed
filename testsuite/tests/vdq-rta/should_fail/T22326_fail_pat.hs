{-# LANGUAGE RequiredTypeArguments #-}

module T22326_fail_pat where

import Prelude
import Data.Proxy (Proxy(Proxy))

import Data.Kind (Type)

f :: forall (a :: Type) -> Proxy a
f (type Int) = Proxy