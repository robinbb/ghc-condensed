module T27106 where

import Prelude  -- prelude-imports: no dump; list the names by hand

{-# NOINLINE weird #-}
weird :: Int -> a
weird x = weird x
