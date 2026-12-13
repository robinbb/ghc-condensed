module T23019
  (
  eexponent
  , List(..), TowerDouble(..)) where

import Prelude (fromInteger)

import Data.Function ((.))
import Data.Int (Int)
import Prelude (Double, RealFloat(exponent))

-- spine lazy, value strict list of doubles
data List
  = Nil
  | {-# UNPACK #-} !Double :! List

infixr 5 :!

newtype TowerDouble = Tower { getTower :: List }

primal :: TowerDouble -> Double
primal (Tower (x:!_)) = x
primal _ = 0

eexponent :: TowerDouble -> Int
eexponent = exponent . primal

