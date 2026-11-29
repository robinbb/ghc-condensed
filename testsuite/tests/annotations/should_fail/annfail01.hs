module Annfail01 where
import Prelude  -- prelude-imports: no dump; list the names by hand
-- Testing annotating things that don't exist

{-# ANN type Foo (1 :: Int) #-}
{-# ANN f (1 :: Int) #-}