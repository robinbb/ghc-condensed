{-# OPTIONS_GHC -Wno-x-partial #-}

module KeepCafsBase (x) where

import Prelude  -- prelude-imports: no dump; list the names by hand

x :: Int
x = last [1..1000]
