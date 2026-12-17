{-# LANGUAGE Haskell2010 #-}

module DefaultAssociatedTypes where

import Prelude

import Data.Kind (Type)

-- | Documentation for Foo.
class Foo a where
  -- | Documentation for bar and baz.
  bar, baz :: a -> String

  -- | Doc for Qux
  type Qux a :: Type

  -- | Doc for default Qux
  type Qux a = [a]
