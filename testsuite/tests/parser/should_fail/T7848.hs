
module T7848 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Int (Int)

data A = (:&&) Int Int | A Int Int

x (+) ((%)@_z) ((:&&) _a _b) (_c :&& _d) (_e `A` _f) (A _g _h) = y ((+), (%))
  where infixl 3 `y`
        y _ = (&)
        {-# INLINE (&) #-}
        {-# SPECIALIZE (&) :: a #-}
        (&) = 'c'
