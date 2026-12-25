{-# language PatternSynonyms, ViewPatterns #-}
module T16682a where

import Data.Bool (Bool(True))

-- Opaque, a view that can fail, so that the pragma is not decided
pattern Unit <- ((\() -> True) -> True) where Unit = ()

{-# complete Unit #-}

f Unit = () -- No warnings
