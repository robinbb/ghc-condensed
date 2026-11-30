{-# OPTIONS_GHC -Wall #-}
{-# LANGUAGE ViewPatterns #-}

module ShouldCompile where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.Int (Int)
import Prelude (Num((+)))

f :: Int -> Int
f ((+1) -> 1) = 5
f _           = 3

-- Should not give an overlapping-patterns or non-exhaustive-patterns error
-- See #2395
