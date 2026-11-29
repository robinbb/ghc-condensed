{-# LANGUAGE TypeFamilies, ConstraintKinds #-}
module ShouldFail where

import Data.Bool (Bool)
import Data.Char (Char)
import Data.Int (Int)

import GHC.Exts( Constraint )

type family F a :: Constraint

class C a where

-- Should be rejected because of the type family
instance (F a) => C [[a]] where
