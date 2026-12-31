{-# LANGUAGE UnboxedTuples #-}
module T8762 where

import Prelude

type Ty a = Int

bug :: Ty a -> (# Ty a, () #)
bug ty = (# ty, () #)

foo = let (# _a, _b #) = bug undefined
      in ()
