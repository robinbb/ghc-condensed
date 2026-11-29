{-# LANGUAGE TypeFamilies #-}

module T14729 where

import Data.Bool (Bool)
import Data.Int (Int)
import Prelude (undefined)

import Data.Kind

data P k :: k -> Type

type family F a
type instance F Int = Bool

x :: forall (x :: Bool). P (F Int) x
x = undefined

y = x
