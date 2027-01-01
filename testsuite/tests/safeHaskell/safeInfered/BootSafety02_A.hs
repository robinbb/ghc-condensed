{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}
module BootSafety02_A where

import Prelude
import {-# SOURCE #-} BootSafety02 (g)

k :: Int -> Int
k = g
