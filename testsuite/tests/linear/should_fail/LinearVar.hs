{-# LANGUAGE LinearTypes #-}
module LinearVar where

import Prelude (undefined)

import GHC.Types (Multiplicity)

f :: a %(m :: Multiplicity) -> b
f = undefined :: a -> b
