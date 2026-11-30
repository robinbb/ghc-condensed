-- Pattern synonyms

{-# LANGUAGE PatternSynonyms #-}
module ShouldCompile where

import Data.Eq ((==))
import Prelude (fromInteger)

pattern P = 42
