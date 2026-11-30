{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE
  UndecidableInstances #-}

module T19977b where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Prelude (undefined)

-- See Note [Inferring principal types] in Ghc.Tc.Solver

class C a
class D a where
  d :: a
instance C a => D a where
  d = undefined
h = d

g :: D a => a
g = h
