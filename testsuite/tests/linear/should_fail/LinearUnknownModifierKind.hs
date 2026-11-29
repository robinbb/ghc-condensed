{-# LANGUAGE LinearTypes #-}
module LinearUnknownModifierKind where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Types (Multiplicity)

-- We should suggest that _ :: Multiplicity
f :: a %m -> a
f x = x

g :: a %(m :: k) -> a
g x = x
