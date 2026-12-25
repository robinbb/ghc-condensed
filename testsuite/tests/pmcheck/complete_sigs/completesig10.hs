{-# LANGUAGE PatternSynonyms, ViewPatterns #-}
{-# OPTIONS_GHC -Wall #-}
module Completesig10 where

import Data.Bool (Bool(True, False))

-- The COMPLETE pragmas name opaque synonyms, views that can fail, whose
-- claims the checker trusts: a pragma over data constructors would be
-- decided, and an error when false.

-- Multiple competing COMPLETE sigs AHHH!!

data T = A' | B' | C' | D' | E'

pattern A, B, C, D, E :: T
pattern A <- ((\case { A' -> True; _ -> False }) -> True) where A = A'
pattern B <- ((\case { B' -> True; _ -> False }) -> True) where B = B'
pattern C <- ((\case { C' -> True; _ -> False }) -> True) where C = C'
pattern D <- ((\case { D' -> True; _ -> False }) -> True) where D = D'
pattern E <- ((\case { E' -> True; _ -> False }) -> True) where E = E'

{-# COMPLETE A,B #-}
{-# COMPLETE C,D #-}

-- Completely overlapping
m1 :: T -> ()
m1 A = ()
m1 B = ()
m1 C = ()
m1 D = ()

-- Incomplete overlap
m2 :: T -> ()
m2 B = ()
m2 D = ()

-- Redundant incomplete overlap
m3 :: T -> ()
m3 B = ()
m3 C = ()
m3 D = ()

-- One matches

m4 :: T -> ()
m4 C = ()
m4 D = ()
