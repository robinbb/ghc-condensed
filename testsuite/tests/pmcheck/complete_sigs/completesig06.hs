{-# LANGUAGE PatternSynonyms, ViewPatterns #-}
{-# OPTIONS_GHC -Wall #-}
module Completesig06 where

import Data.Bool (Bool(True, False))

-- The COMPLETE pragmas name opaque synonyms, views that can fail, whose
-- claims the checker trusts: a pragma over data constructors would be
-- decided, and an error when false.

-- Some non-exhaustive examples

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

m2 :: T -> ()
m2 B = ()
m2 C = ()

m3 :: T -> ()
m3 C = ()

m4 :: T -> S -> ()
m4 A E = ()
m4 A F = ()
m4 B F = ()
m4 B E = ()

m5 :: T -> S -> ()
m5 C D = ()
