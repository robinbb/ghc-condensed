-- Pattern synonyms

{-# LANGUAGE PatternSynonyms #-}
module ShouldCompile where

import Prelude

data T a where
        MkT :: (Eq b) => a -> b -> T a

pattern P x <- MkT 42 x
