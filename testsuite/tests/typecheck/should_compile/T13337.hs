{-# LANGUAGE TypeOperators, GADTs #-}

module T13337 where

import Data.Maybe (Maybe(Just, Nothing))
import Data.Int (Int)

import Data.Typeable
import Data.Kind

f :: forall k (a :: k). (Typeable k, Typeable a) => Proxy a -> Proxy Int
f p = case eqT :: Maybe (k :~: Type) of
  Nothing -> Proxy
  Just Refl -> case eqT :: Maybe (a :~: Int) of
    Nothing -> Proxy
    Just Refl -> p
