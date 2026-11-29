{-# LANGUAGE TypeFamilies #-}

module SAKS_017 where

import Data.Maybe (Maybe)
import Data.Bool (Bool)
import Data.Int (Int)

import Data.Kind (Type)

type family F a where
  F Bool = Type
  F (f a) = F a

type family G a where
  G Int = Type

data family T :: F (Maybe Bool) -> t
data instance T (a :: G Int) = MkT a
