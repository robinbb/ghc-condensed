{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE TypeOperators #-}

module T15380 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

class Generic a where
  type Rep a :: Type

class PGeneric a where
  type To a (x :: Rep a) :: a

type MDefault :: a -> a
type family MDefault x where
  MDefault x = To (M x)

class C a where
  type M (x :: a) :: a
  type M (x :: a) = MDefault x
