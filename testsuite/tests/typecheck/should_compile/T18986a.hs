{-# LANGUAGE GADTs, TypeApplications,
             TypeAbstractions, TypeFamilies #-}

module T18986a where

import Data.Maybe (Maybe)
import Data.Int (Int)

import Data.Kind (Type)

data T where
  MkT :: forall (f :: forall k. k -> Type).
    f Int -> f Maybe -> T

type family Id a where
  Id a = a

k1 :: T -> ()
k1 (MkT @(f :: forall k . k -> Type) (_ :: f Int) (_ :: f Maybe)) = ()

k2 :: T -> ()
k2 (MkT @f (_ :: f Int) (_ :: f Maybe)) = ()

k3 :: T -> ()
k3 (MkT @(f :: forall k . k -> Type) (_ :: Id f (Id Int)) (_ :: f Maybe)) = ()
