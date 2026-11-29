{-# LANGUAGE PartialTypeSignatures #-}
module UnnamedConstraintWildcard2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo :: _ a => a -> String
foo x = show x
