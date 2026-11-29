{-# LANGUAGE DeriveGeneric, TypeFamilies      #-}

module GenCannotDoRep1_8 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)
import GHC.Generics

data B a = B (a -> Int)

type family TF (a :: Type) :: Type

-- We do not support type families
data T a = T (TF a) deriving Generic1
