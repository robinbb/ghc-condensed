{-# LANGUAGE ConstraintKinds, PartialTypeSignatures, NamedWildCards #-}
module NamedExtraConstraintsWildcard where

import Prelude

foo :: (Eq a, _a) => a -> a
foo = undefined
