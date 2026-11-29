{-# LANGUAGE PartialTypeSignatures #-}
module UnnamedConstraintWildcard1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo :: Show _ => a -> String
foo x = show x
