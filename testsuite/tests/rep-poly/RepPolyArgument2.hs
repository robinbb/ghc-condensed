{-# LANGUAGE TypeApplications #-}

module RepPolyArgument2 where

import Prelude

import GHC.Exts

type R :: RuntimeRep
type family R where { R = IntRep }

foo = undefined (undefined @R)
