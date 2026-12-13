{-# LANGUAGE Safe #-}
module C (a, C(), D(..)) where

import Prelude (fromInteger)

import Data.Eq (Eq((==)))
import Data.Int (Int)

a :: Int
a = 1

_b :: Int
_b = 2

data C a = C a Int

-- C's constructor stays unexported; this instance uses it (an unused name is an error here).
instance Eq (C a) where
  C _ n == C _ m = n == m

data D a = D a Int

