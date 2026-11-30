module Annfail10 where
-- Testing ambiguity in annotations

import Prelude  -- prelude-imports: no dump; list the names by hand

{-# ANN module 1 #-}

{-# ANN type Foo 1 #-}

data Foo = Bar

{-# ANN f Nothing #-}
f x = x
