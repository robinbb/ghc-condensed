{-# LANGUAGE LinearTypes, RequiredTypeArguments, TypeData #-}

module ModifiersUnknownKind where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Types (Multiplicity(..))

f1 :: a %m -> b
f1 = undefined

f2 :: a %(m :: Multiplicity) -> b %m -> c
f2 = undefined
