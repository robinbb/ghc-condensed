{-# LANGUAGE PatternSynonyms, ViewPatterns #-}

module T13349b where

import Data.Bool (Bool(True, False))
import Data.Maybe (Maybe(Just, Nothing))

-- Opaque, a view that can fail, so that the pragma is not decided
pattern Nada <- ((\case { Nothing -> True; _ -> False }) -> True) where Nada = Nothing

-- Not orphan because it mentions the locally-defined Nada.
{-# COMPLETE Just, Nada #-}
