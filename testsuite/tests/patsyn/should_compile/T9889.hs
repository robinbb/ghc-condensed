{-# LANGUAGE PatternSynonyms #-}
module ShouldCompile where

import Data.Bool (Bool(True))

pattern Id x = x

x = case True of { Id x' -> x' }
