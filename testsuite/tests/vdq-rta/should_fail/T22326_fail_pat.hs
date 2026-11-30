{-# LANGUAGE RequiredTypeArguments #-}

module T22326_fail_pat where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Int (Int)

import Data.Kind (Type)

f :: forall (a :: Type) -> ()
f (type Int) = ()