module Annfail07 where
-- Testing normal type errors in annotations

import Prelude  -- prelude-imports: no dump; list the names by hand

{-# ANN module (head True) #-}

{-# ANN type Foo (head True) #-}

data Foo = Bar

{-# ANN f (head True) #-}
f x = x