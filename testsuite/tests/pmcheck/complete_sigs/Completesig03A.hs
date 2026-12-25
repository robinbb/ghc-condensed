{-# LANGUAGE PatternSynonyms, ViewPatterns #-}
module Completesig03A where

import Data.Bool (Bool(True, False))

-- The COMPLETE pragmas name opaque synonyms, views that can fail, whose
-- claims the checker trusts: a pragma over data constructors would be
-- decided, and an error when false.

data A = A' | B'

pattern A, B :: A
pattern A <- ((\case { A' -> True; _ -> False }) -> True) where A = A'
pattern B <- ((\case { B' -> True; _ -> False }) -> True) where B = B'

{-# COMPLETE A #-}
