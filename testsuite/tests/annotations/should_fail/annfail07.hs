module Annfail07 where
-- Testing normal type errors in annotations

import Prelude  -- prelude-imports: no dump; list the names by hand

{-# ANN module (fst True) #-}

{-# ANN type Foo (fst True) #-}

data Foo = Bar

{-# ANN f (fst True) #-}
f x = x