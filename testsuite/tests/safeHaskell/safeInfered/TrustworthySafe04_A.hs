{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}
module TrustworthySafe04_A where

import Prelude
import {-# SOURCE #-} TrustworthySafe04 (g)

k :: Int -> Int
k = g
