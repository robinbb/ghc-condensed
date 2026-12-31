{-# LANGUAGE RequiredTypeArguments #-}

module T24318 where

import Prelude

import Data.Kind

f :: forall (a :: Type) -> a
f (type _) _ = True
