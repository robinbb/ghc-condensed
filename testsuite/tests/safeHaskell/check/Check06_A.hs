{-# LANGUAGE Haskell2010 #-}
-- safe inferred, with requirement base is trusted
module Check06_A where

import Prelude (fromInteger)

import Data.Int (Int)
import Prelude (Num((+)))

mainM :: Int -> Int
mainM n = n + 1

