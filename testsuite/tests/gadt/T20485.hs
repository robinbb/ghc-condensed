{-# LANGUAGE PatternSynonyms, GHC2021 #-}
module T20485 where

import Data.Type.Equality
import Prelude (error)

f :: a :~: b -> a -> b
f Refl x = x

pattern ReflPat = Refl

g :: a :~: b -> a -> b
g ReflPat x = x
g _ _ = error "g: unexpected arguments"
