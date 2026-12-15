{-# LANGUAGE TypeFamilies #-}
module T5938 where

import Data.Maybe (Maybe)
import Data.Bool (Bool)
import Data.Char (Char)
import Data.Int (Int)

import Data.Kind (Type)

type family KindFam (a :: k)
type instance KindFam (_ :: Type) = Int
type instance KindFam (_ :: Bool) = Bool
type instance KindFam (_ :: Maybe _) = Char -- doesn't work
