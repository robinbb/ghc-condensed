{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Trustworthy #-}
module BootSafety03_A where

import Prelude
import System.IO.Unsafe ()
import {-# SOURCE #-} BootSafety03 (g)

k :: Int -> Int
k = g
