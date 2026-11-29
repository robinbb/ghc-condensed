{-# Language GADTs, TypeFamilies #-}
module Fam where

import Data.Eq (Eq)
import Text.Show (Show)

import Data.Kind (Type)

data Cmp a where
 Sup ::      Cmp a
 V   :: a -> Cmp a
 deriving (Show, Eq)

data family   CmpInterval (a :: Cmp k) (b :: Cmp k) :: Type
data instance CmpInterval (V (c :: Type)) Sup = Starting c
  deriving( Show )
