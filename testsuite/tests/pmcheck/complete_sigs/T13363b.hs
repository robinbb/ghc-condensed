{-# LANGUAGE PatternSynonyms, ViewPatterns #-}

module Lib where

import Prelude (fromInteger)

import Data.Eq (Eq)
import Prelude (error)
import Data.Bool (Bool(True, False))

-- The COMPLETE pragmas name opaque synonyms, views that can fail, whose
-- claims the checker trusts: a pragma over data constructors would be
-- decided, and an error when false.

data T = A' | B | C'
  deriving Eq

pattern A :: T
pattern A <- ((\case { A' -> True; _ -> False }) -> True) where A = A'

pattern BC :: T
pattern BC <- ((\case { C' -> True; _ -> False }) -> True) where BC = C'

{-# COMPLETE A, BC #-}

f A  = 1
f B  = 2
f BC = 3
f _  = error "impossible"
