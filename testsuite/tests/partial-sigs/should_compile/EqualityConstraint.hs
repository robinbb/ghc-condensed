{-# LANGUAGE PartialTypeSignatures, TypeFamilies #-}
module EqualityConstraint where

import Data.Bool (Bool(False, True))
import Prelude (type (~))

foo :: a ~ Bool => (a, _)
foo = (True, False)
