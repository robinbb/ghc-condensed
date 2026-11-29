-- inspired by comment:25 on #12708


module LevPolyBounded where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind
import GHC.Exts

type XBounded :: TYPE r -> Constraint
class XBounded a where
  minBound :: a
  maxBound :: a
