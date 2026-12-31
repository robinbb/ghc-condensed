{-# LANGUAGE LinearTypes, MultiWayIf #-}
module T20023 where

import Prelude

f :: Bool -> a %1-> a
f b x = if | b -> x
           | otherwise -> x
