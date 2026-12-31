{-# LANGUAGE DeriveGeneric #-}
module T15012a where

import Prelude

import GHC.Generics

type FakeOut a = Int

data family   TyFamily y z
data instance TyFamily _ b = TyFamily Int (FakeOut b)
  deriving Generic1
