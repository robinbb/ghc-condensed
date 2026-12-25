{-# LANGUAGE PatternSynonyms, ViewPatterns #-}
{-# OPTIONS_GHC -Wall #-}
module Simple where

import Data.Bool (Bool(True, False))

-- The COMPLETE pragmas name opaque synonyms, views that can fail, whose
-- claims the checker trusts: a pragma over data constructors would be
-- decided, and an error when false.

pattern Foo :: ()
pattern Foo <- ((\() -> True) -> True) where Foo = ()

a :: () -> ()
a Foo = ()

data A = B' | C' | D'

pattern B, C, D :: A
pattern B <- ((\case { B' -> True; _ -> False }) -> True) where B = B'
pattern C <- ((\case { C' -> True; _ -> False }) -> True) where C = C'
pattern D <- ((\case { D' -> True; _ -> False }) -> True) where D = D'

{-# COMPLETE Foo #-}
{-# COMPLETE B,C #-}
{-# COMPLETE B #-}

b :: A -> A
b B = B
b C = C
