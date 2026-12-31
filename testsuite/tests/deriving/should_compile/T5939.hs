{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE StandaloneDeriving #-}
module T5939 where

import Prelude

import GHC.Generics

data T a = T a
deriving instance Generic (T Bool)

data family TFam a b c
data instance TFam Int _ _
deriving instance Generic (TFam Int Bool c)
