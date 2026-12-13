module C (bar) where

import Prelude  -- prelude-imports: no dump; list the names by hand

bar = 3
foo = 4
{-# ANN foo () #-}
