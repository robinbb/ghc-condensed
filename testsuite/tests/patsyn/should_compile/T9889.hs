{-# LANGUAGE PatternSynonyms #-}
module ShouldCompile where

import Prelude

pattern Id x = x

x = case True of { Id x' -> x' }
