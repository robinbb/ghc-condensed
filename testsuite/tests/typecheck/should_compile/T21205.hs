{-# language Haskell2010
           , AllowAmbiguousTypes
           , TypeFamilies #-}

module T20855b where

import Prelude (fromInteger, maybe, error)

import Data.Int (Int)

import Data.Kind ( Constraint, Type )
import GHC.Exts ( TYPE, RuntimeRep(..), LiftedRep )
import qualified Data.List.NonEmpty as NE

type R :: Type -> RuntimeRep
type family R a where
  R () = LiftedRep

type C :: Type -> Constraint
class C a where
  type T a :: TYPE (R a)
  foo :: () -> T a

instance C () where
  type T () = Int
  foo _ = maybe (error "head: empty list") NE.head (NE.nonEmpty [ a | a <- [ 12345 ] ])
