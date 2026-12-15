
module Annfail03 where
-- Testing annotating something with a value defined + Typeabled / Dataed in same module

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Data

data InModule = InModule
              deriving (Data)

{-# ANN module InModule #-}

{-# ANN type Foo InModule #-}
data Foo = Bar

{-# ANN f InModule #-}
f x = x