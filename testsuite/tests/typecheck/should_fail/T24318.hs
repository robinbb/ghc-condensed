{-# LANGUAGE RequiredTypeArguments #-}

module T24318 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool(True))

import Data.Kind

f :: forall (a :: Type) -> Bool
f (type t) x = True
