{-# LANGUAGE GADTs, PatternSynonyms, ViewPatterns, TypeAbstractions #-}

module T19847 where

import Prelude (fromInteger)
import Prelude (error)

import Data.Maybe (Maybe(Just))
import Data.Bool (Bool(False))
import Data.Int (Int)
import Prelude (type (~))

import Data.Kind
import Type.Reflection

pattern Is :: forall (b :: Type) (a :: Type). Typeable b => (a ~ b) => TypeRep a
pattern Is <- (eqTypeRep (typeRep @b) -> Just HRefl)
  where Is = typeRep

def :: TypeRep a -> a
def x = case x of
  Is @Int  -> 10
  Is @Bool -> False
  _ -> error "def: unexpected value"
