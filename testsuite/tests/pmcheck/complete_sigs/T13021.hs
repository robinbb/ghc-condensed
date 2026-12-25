{-# LANGUAGE PatternSynonyms, ViewPatterns #-}
module Lib where

import Data.Bool (Bool(True, False))

-- The COMPLETE pragmas name opaque synonyms, views that can fail, whose
-- claims the checker trusts: a pragma over data constructors would be
-- decided, and an error when false.

data T = A' | B' | C'

pattern A, B, C :: T
pattern A <- ((\case { A' -> True; _ -> False }) -> True) where A = A'
pattern B <- ((\case { B' -> True; _ -> False }) -> True) where B = B'
pattern C <- ((\case { C' -> True; _ -> False }) -> True) where C = C'

{-# COMPLETE B #-}

foo :: T -> ()
foo A = ()
foo B = ()
