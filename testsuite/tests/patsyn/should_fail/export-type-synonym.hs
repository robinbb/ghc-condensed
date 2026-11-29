{-# LANGUAGE PatternSynonyms #-}

module Foo ( A(P) ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

data A = A
data B = B

type C = B

pattern P :: C
pattern P = B
