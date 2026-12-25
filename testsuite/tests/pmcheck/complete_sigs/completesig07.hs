{-# LANGUAGE PatternSynonyms, ViewPatterns #-}
{-# OPTIONS_GHC -Wall #-}
module Completesig07 where

import Data.Bool (Bool(True, False))

-- The COMPLETE pragmas name opaque synonyms, views that can fail, whose
-- claims the checker trusts: a pragma over data constructors would be
-- decided, and an error when false.

-- Some overlapping examples

data T = A' | B' | C'
data S = D' | E' | F'

pattern A, B, C :: T
pattern A <- ((\case { A' -> True; _ -> False }) -> True) where A = A'
pattern B <- ((\case { B' -> True; _ -> False }) -> True) where B = B'
pattern C <- ((\case { C' -> True; _ -> False }) -> True) where C = C'
pattern D, E, F :: S
pattern D <- ((\case { D' -> True; _ -> False }) -> True) where D = D'
pattern E <- ((\case { E' -> True; _ -> False }) -> True) where E = E'
pattern F <- ((\case { F' -> True; _ -> False }) -> True) where F = F'

{-# COMPLETE A, B #-}
{-# COMPLETE D #-}

m1 :: T -> ()
m1 A = ()
m1 A = ()
m1 B = ()

m2 :: T -> S -> ()
m2 A D = ()
m2 B D = ()
m2 A D = ()

m3 :: T -> ()
m3 C = ()
m3 C = ()
