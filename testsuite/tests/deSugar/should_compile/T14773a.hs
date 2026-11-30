{-# LANGUAGE MultiWayIf #-}

module T14773a where

import Prelude (fromInteger)

import Data.Bool (Bool, otherwise)
import Data.Int (Int)

foo :: Bool -> Int
foo b = if | b -> 1

bar :: Bool -> Int
bar b = if | b         -> 1
           | otherwise -> 2
