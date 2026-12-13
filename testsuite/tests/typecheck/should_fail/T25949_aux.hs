
{-# LANGUAGE TypeFamilies #-}

module T25949_aux
  ( Opaque, OutOfScope
  , OpaqueNT
  , OutOfScopeNT(..)
  , FamNT(MkOutOfScopeFamNT)
  )
  where

import Data.Eq (Eq((==)))
import Data.Int (Int)

import Data.Kind

newtype OpaqueNT = MkOpaqueNT Int
newtype OutOfScopeNT = MkOutOfScopeNT Int

type FamNT :: Type -> Type
data family FamNT a

data Opaque
data OutOfScope

newtype instance FamNT Opaque = MkOpaqueFamNT Int
newtype instance FamNT OutOfScope = MkOutOfScopeFamNT Int

-- the opaque constructors stay unexported; these instances use them (an
-- unused name is an error here).
instance Eq OpaqueNT where
  MkOpaqueNT a == MkOpaqueNT b = a == b
instance Eq (FamNT Opaque) where
  MkOpaqueFamNT a == MkOpaqueFamNT b = a == b
