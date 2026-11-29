{-# LANGUAGE TypeFamilies, ConstraintKinds #-}

module T20356 where

import Data.Eq (Eq)

import GHC.Types

type family Id (a :: k -> Constraint) :: l -> Constraint
type instance Id f = f

type T :: Constraint -> Constraint
type T = Id Eq

data Proxy p = MkProxy

id' :: f a -> f a
id' x = x

z = id' (MkProxy @T)
