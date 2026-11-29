{-# LANGUAGE TypeFamilies #-}

module ShouldCompile where

import Data.Int (Int)
import Prelude (Num((+)), type (~))

plus :: (a ~ (Int -> Int)) => Int -> a
plus x y = x + y
