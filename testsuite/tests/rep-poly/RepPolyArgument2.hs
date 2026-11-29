{-# LANGUAGE TypeApplications, TypeFamilies #-}

module RepPolyArgument2 where

import Prelude (undefined)

import GHC.Exts

type R :: RuntimeRep
type family R where { R = IntRep }

foo = undefined (undefined @R)
