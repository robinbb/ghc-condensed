{-# LANGUAGE RequiredTypeArguments #-}

module T22326_fail_pat where

import Data.Eq ((==))
import Data.Proxy (Proxy(Proxy))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Int (Int)

import Data.Kind (Type)

f :: forall (a :: Type) -> Proxy a
f (type Int) = Proxy