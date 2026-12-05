{-# LANGUAGE UnboxedTuples #-}
module T8762 where

import Data.Int (Int)
import Prelude (undefined)

type Ty a = Int

bug :: Ty a -> (# Ty a, () #)
bug ty = (# ty, () #)

foo = let (# _a, _b #) = bug undefined
      in ()
