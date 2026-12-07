{-# LANGUAGE LinearTypes, MultiWayIf #-}
module T20023 where

import Data.Bool (Bool, otherwise)

f :: Bool -> a %1-> a
f b x = if | b -> x
           | otherwise -> x
