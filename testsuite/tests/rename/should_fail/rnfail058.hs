module MultipleWarnings where

import Prelude  -- prelude-imports: no dump; list the names by hand

{-# DEPRECATED foo "Don't use me" #-}
{-# DEPRECATED foo "Don't use me" #-}
foo :: Int
foo = 2