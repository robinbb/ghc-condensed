{-# LANGUAGE PatternSynonyms #-}
module Foo (A(P)) where

import Prelude  -- prelude-imports: no dump; list the names by hand

data A = A

data B = B

pattern P :: () => (f ~ B) => f
pattern P = B
