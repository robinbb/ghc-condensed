-- Pattern synonyms

{-# LANGUAGE PatternSynonyms, GADTs #-}
module ShouldCompile where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.Eq (Eq)

data T a where
        MkT :: (Eq b) => a -> b -> T a

pattern P x <- MkT 42 x
