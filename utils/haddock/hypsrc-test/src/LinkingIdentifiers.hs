{-# LANGUAGE Haskell2010 #-}
-- Tests that the identifiers/operators are properly linked even when:
--
--   * backquoted, parenthesized, vanilla
--   * qualified, not-qualified
--
module LinkingIdentifiers where

import Prelude

ident :: Int -> Int -> Int
x `ident` 2 = (x `ident` 2) + (x `LinkingIdentifiers.ident` 2)
ident x 3 = ident x 2 + LinkingIdentifiers.ident x 2
ident _ _ = error "ident: unexpected arguments"

(++:++) :: Int -> Int -> Int
x ++:++ 2 = (x ++:++ 2) + (x LinkingIdentifiers.++:++ 2)
(++:++) x 3 = (++:++) x 2 + (LinkingIdentifiers.++:++) x 2
_ ++:++ _ = error "(++:++): unexpected arguments"
