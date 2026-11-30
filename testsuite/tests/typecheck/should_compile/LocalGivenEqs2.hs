{-# LANGUAGE TypeFamilies, GADTSyntax, ExistentialQuantification #-}

-- This one should be rejected.
-- See Note [Tracking Given equalities] in GHC.Tc.Solver.InertSet

module LocalGivenEqs2 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool(True))
import Prelude (type (~))

type family F a
type family G b

data T where
  MkT :: F a ~ G b => a -> b -> T

f (MkT _ _) = True
