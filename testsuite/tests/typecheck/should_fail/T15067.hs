{-# LANGUAGE UnboxedSums #-}

module T15067 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool)
import Data.Int (Int)

import Type.Reflection

floopadoop :: TypeRep (# Bool | Int #)
floopadoop = typeRep
