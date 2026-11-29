{-# LANGUAGE ConstraintKinds, PartialTypeSignatures, NamedWildCards #-}
module NamedExtraConstraintsWildcard where

import Data.Eq (Eq)
import Prelude (undefined)

foo :: (Eq a, _a) => a -> a
foo = undefined
