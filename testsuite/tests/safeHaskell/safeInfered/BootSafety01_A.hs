{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}
module BootSafety01_A where

import Prelude
import {-# SOURCE #-} BootSafety01 (g)

k :: Int -> Int
k = g
