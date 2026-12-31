{-# LANGUAGE Haskell2010 #-}
module T8743 where

import Prelude

import Data.Kind (Type)
class ToRow (a :: Type)
instance ToRow (Maybe a)
