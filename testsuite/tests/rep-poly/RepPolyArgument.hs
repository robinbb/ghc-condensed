{-# LANGUAGE TypeApplications, TypeFamilies #-}

module RepPolyArgument where

import Prelude (undefined)

import GHC.Exts

type R :: forall k. k
data family R

foo = undefined (undefined @(R @RuntimeRep))
