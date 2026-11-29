{-# LANGUAGE UnboxedSums #-}

module T15067 where

import Data.Bool (Bool)
import Data.Int (Int)

import Type.Reflection

floopadoop :: TypeRep (# Bool | Int #)
floopadoop = typeRep
