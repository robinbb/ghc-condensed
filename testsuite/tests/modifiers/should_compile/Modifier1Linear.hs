{-# LANGUAGE LinearTypes, RequiredTypeArguments, TypeData #-}

module Modifier1Linear where

import GHC.TypeLits (Nat)

f :: a %1 %01 %(1 :: Nat) -> a
f x = x
