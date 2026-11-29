{-# LANGUAGE LinearTypes #-}
module LinearPartialSig where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Types (Multiplicity)

-- We should suggest that _ :: Multiplicity
f :: a %_ -> a
f x = x

g :: a %(_ :: k) -> a
g x = x

h :: a %(_ :: Multiplicity) -> a
h x = x
