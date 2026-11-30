module T22997 where

import Prelude (fromInteger)

import Data.Enum (Enum(succ))
import Data.Int (Int)
import Prelude (Integer, Num((+)))

{-# OPAQUE trivial #-}
trivial :: Int -> Int
trivial = succ

{-# OPAQUE pap #-}
pap :: Integer -> Integer
pap = (42 +)
