{-# LANGUAGE TypeFamilies #-}

module ClosedFam3 where

import Data.Bool (Bool)
import Data.Char (Char)
import Data.Int (Int)
import Prelude (Double)

import Data.Kind (Type)

type family Foo a where
  Foo Int = Bool

type family Bar a where
  Bar Int = Bool
  Bar Double = Char

type Baz :: k -> Type
type family Baz a where
  Baz Int = Bool
