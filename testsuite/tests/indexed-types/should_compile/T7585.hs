{-# LANGUAGE TypeOperators #-}

module Bug where

import Prelude

import Data.Kind

data SBool :: Bool -> Type where
  SFalse :: SBool False
  STrue :: SBool True

data SList :: [Bool] -> Type where
  SNil :: SList '[]
  SCons :: SBool h -> SList t -> SList (h ': t)

type family (a :: [k]) :==: (b :: [k]) :: Bool where
  '[] :==: '[] = True
  (_ ': _) :==: (_ ': _) = True
  _ :==: _ = False

(%==%) :: SList ls1 -> SList ls2 -> SBool (ls1 :==: ls2)
SNil %==% (SCons _ _) = SFalse
_ %==% _ = error "%==%: unexpected arguments"
