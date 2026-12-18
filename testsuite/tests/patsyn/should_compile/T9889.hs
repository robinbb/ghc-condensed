{-# LANGUAGE PatternSynonyms #-}
module ShouldCompile where

import Data.Bool (Bool(True))
import Prelude (error)

pattern Id x = x

x = case True of { Id x' -> x'; _ -> error "x: unexpected value" }
