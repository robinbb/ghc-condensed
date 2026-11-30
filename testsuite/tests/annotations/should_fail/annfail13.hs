module Annfail13 where
-- Testing that brackets are mandatory in the ANN syntax

{-# ANN f id 1 #-}
{-# ANN f 1 :: Int #-}
import Prelude  -- prelude-imports: no dump; list the names by hand

f x = x