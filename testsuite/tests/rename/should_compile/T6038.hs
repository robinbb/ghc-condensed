{-# LANGUAGE ViewPatterns, BangPatterns #-}

module T6038 where

import Data.Int (Int)
import Prelude (Num(negate, (+)))

data T = MkT { x,y :: Int }

f (MkT { x = !v, y = negate -> w }) = v + w
