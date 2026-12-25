{-# LANGUAGE PatternSynonyms, ViewPatterns #-}
{-# OPTIONS_GHC -Wall #-}
module Completesig08 where

import Data.Bool (Bool(True, False))
import Data.Maybe (Maybe(Just, Nothing))

-- The COMPLETE pragmas name opaque synonyms, views that can fail, whose
-- claims the checker trusts: a pragma over data constructors would be
-- decided, and an error when false.

-- Nested matching

data T = A' S | B'
data S = D' | E'

pattern A :: S -> T
pattern A s <- ((\case { A' s' -> Just s'; _ -> Nothing }) -> Just s) where A s = A' s
pattern B :: T
pattern B <- ((\case { B' -> True; _ -> False }) -> True) where B = B'
pattern D, E :: S
pattern D <- ((\case { D' -> True; _ -> False }) -> True) where D = D'
pattern E <- ((\case { E' -> True; _ -> False }) -> True) where E = E'

{-# COMPLETE A #-}
{-# COMPLETE D #-}

m1 :: T -> ()
m1 (A D) = ()
