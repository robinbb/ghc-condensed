{-# LANGUAGE TypeFamilies #-}
module T11407 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

type Const a b = a

data family UhOh (f :: k1) (a :: k2) (b :: k3)
data instance UhOh (_ :: Type -> Type -> Type) (a :: _ a) (_ :: Const Type a) = UhOh
