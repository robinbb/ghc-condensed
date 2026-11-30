module OpaqueNoAbsentArgWW where

import Prelude (fromInteger)

import Data.Bool (Bool)
import Data.Eq (Eq((==)))
import Data.Int (Int)

f :: Int -> Int -> Bool
f _ i = i == 0
{-# OPAQUE f #-}
