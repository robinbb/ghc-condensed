{-# OPTIONS_GHC -Wno-redundant-constraints #-}
{-# LANGUAGE PatternSynonyms, ViewPatterns #-}

-- Pattern synonyms

module ShouldCompile where

import Prelude

data T a where
        MkT :: (Eq b) => a -> b -> T a

f :: (Show a) => a -> Bool
f = undefined

pattern P x <- MkT (f -> True) x
