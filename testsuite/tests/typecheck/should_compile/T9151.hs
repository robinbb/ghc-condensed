{-# LANGUAGE UndecidableInstances #-}
{-# LANGUAGE TypeAbstractions #-}

module T9151 where

import Prelude

import Data.Kind
import Data.Proxy

type PEnum :: KProxy a -> Constraint
class PEnum @a kproxy where
  type ToEnum (x :: a) :: Bool
  type ToEnum _ = TEHelper

type TEHelper = ToEnum Int
