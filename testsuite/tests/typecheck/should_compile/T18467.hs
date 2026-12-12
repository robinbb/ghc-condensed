{-# LANGUAGE GHC2021 #-}
{-# OPTIONS_GHC -fdefer-type-errors #-}

module T18467 where

import Prelude (fromInteger)

import Data.Tuple (fst)
import Data.Bool (Bool(True))
import Data.Int (Int)
import Prelude (Float)

----------------------
x = 3   -- Monomorphism restriction; we get x::alpha

f _y = x::Float
g _ = x::Int

-------------
h v = let t = \y -> (v, y : y) in fst (t True)
