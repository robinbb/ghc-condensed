{-# LANGUAGE UndecidableInstances, UndecidableSuperClasses, ConstraintKinds,
  GADTs, QuantifiedConstraints, TypeApplications #-}

module T19690 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

class c => Hold c
instance c => Hold c

data Dict c = c => Dict

anythingDict :: Dict c
anythingDict = go
  where
    go :: (Hold c => c) => Dict c
    go = Dict
