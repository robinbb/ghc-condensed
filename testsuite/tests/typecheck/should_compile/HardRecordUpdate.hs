
module HardRecordUpdate where

import Prelude

import Data.Kind

type F :: Type -> Type
type family F a where {}

type G :: Type -> Type -> Type -> Type
data family G a b c
data instance G _ _ Char where
  MkG :: { bar :: F a } -> G a Bool Char

g :: F Int -> G Float b Char -> G Int b Char
g i r = r { bar = i }
