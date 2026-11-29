module Annfail12 where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- Testing errors hidden in annotations

{-# ANN f (error "You were meant to see this error!" :: Int) #-}
f x = x