{-# language Haskell2010
           , AllowAmbiguousTypes
           , TypeFamilies #-}
{-# OPTIONS_GHC -Wno-x-partial #-}

module T20855b where

import Prelude (fromInteger)

import Data.List (head)
import Data.Function (($))
import Data.Int (Int)

import Data.Kind ( Constraint, Type )
import GHC.Exts ( TYPE, RuntimeRep(..), LiftedRep )

type R :: Type -> RuntimeRep
type family R a where
  R () = LiftedRep

type C :: Type -> Constraint
class C a where
  type T a :: TYPE (R a)
  foo :: () -> T a

instance C () where
  type T () = Int
  foo _ = head $ [ a | a <- [ 12345 ] ]
