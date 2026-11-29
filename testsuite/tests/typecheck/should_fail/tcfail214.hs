{-# LANGUAGE TypeFamilies, ConstraintKinds #-}
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts( Constraint )

type family F a :: Constraint

class C a where
instance (F a) => C [a] where
