
module T7848 where

import Prelude hiding ((+))

data A = (:&&) Int Int | A Int Int

x (+) ((%)@_z) ((:&&) _a _b) (_c :&& _d) (_e `A` _f) (A _g _h) = y ((+), (%))
  where infixl 3 `y`
        y _ = (&)
        {-# INLINE (&) #-}
        {-# SPECIALIZE (&) :: a #-}
        (&) = 'c'
