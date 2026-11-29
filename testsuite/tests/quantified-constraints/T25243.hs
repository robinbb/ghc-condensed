{-# LANGUAGE QuantifiedConstraints, UndecidableInstances #-}
module T25243 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts
import Data.Kind

type T :: Constraint -> Constraint -> CONSTRAINT IntRep
type T a b = a => b
