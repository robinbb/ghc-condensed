{-# LANGUAGE RequiredTypeArguments #-}

module T24318 where

import Data.Bool (Bool(True))

import Data.Kind

f :: forall (a :: Type) -> Bool
f (type t) x = True
