{-# LANGUAGE UnboxedSums #-}

module T15067 where

import Prelude

import Type.Reflection

floopadoop :: TypeRep (# Bool | Int #)
floopadoop = typeRep
