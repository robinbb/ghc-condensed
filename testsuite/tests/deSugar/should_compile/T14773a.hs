{-# LANGUAGE MultiWayIf #-}

module T14773a where

import Prelude

foo :: Bool -> Int
foo b = if | b -> 1

bar :: Bool -> Int
bar b = if | b         -> 1
           | otherwise -> 2
