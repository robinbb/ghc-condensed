{-# LANGUAGE TypeApplications #-}

module RepPolyArgument where

import Prelude

import GHC.Exts

type R :: forall k. k
data family R

foo = undefined (undefined @(R @RuntimeRep))
