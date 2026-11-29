{-# LANGUAGE GHC2021 #-}
module Annfail02 where
import Prelude  -- prelude-imports: no dump; list the names by hand
-- Testing annotating things that don't exist in the right namespace

data Foo = Bar

{-# ANN Foo (1 :: Int) #-}
{-# ANN type Bar (2 :: Int) #-}