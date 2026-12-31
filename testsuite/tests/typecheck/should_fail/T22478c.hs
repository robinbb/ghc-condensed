{-# LANGUAGE TypeAbstractions #-}

module T22478c where


import Prelude

import Data.Kind (Type, Constraint)
import GHC.Exts (Multiplicity(Many))

data T (a :: Type) = MkT


fShadowing :: T a -> T b -> T a
fShadowing (MkT @_a) = \(MkT @a) -> MkT @a
