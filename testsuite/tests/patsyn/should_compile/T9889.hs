{-# LANGUAGE PatternSynonyms #-}
module ShouldCompile where

import Data.Bool (Bool(True))

pattern Id x = x

Id x = True
