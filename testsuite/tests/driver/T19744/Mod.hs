{-# LANGUAGE PatternSynonyms, ViewPatterns #-}
module Mod where

import Data.Bool (Bool(True))

data T = C

-- Opaque, a view that can fail, so that the pragma is not decided
pattern D <- ((\C -> True) -> True) where D = C

{-# COMPLETE D :: T #-}
