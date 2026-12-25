{-# LANGUAGE PatternSynonyms, ViewPatterns #-}

module Lib where

import Data.Bool (Bool(True, False))

-- The COMPLETE pragmas name opaque synonyms, views that can fail, whose
-- claims the checker trusts: a pragma over data constructors would be
-- decided, and an error when false.

data T = A' | B | C'

pattern A :: T
pattern A <- ((\case { A' -> True; _ -> False }) -> True) where A = A'
pattern P <- ((\case { B -> True; _ -> False }) -> True) where P = B
{-# COMPLETE A, P #-}

f :: T -> ()
f A = ()
