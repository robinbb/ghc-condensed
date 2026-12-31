{-# LANGUAGE PartialTypeSignatures #-}
module EqualityConstraint where

import Prelude

foo :: a ~ Bool => (a, _)
foo = (True, False)
