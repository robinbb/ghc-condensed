{-# OPTIONS_GHC -Wall #-}

module ShouldCompile where

import Prelude (fromInteger)

import Data.List (null)
import Data.Bool (otherwise)
import Data.Int (Int)
import Data.String (String)

f :: String -> Int
f x | null x    = 1
    | otherwise = 2

-- Should not give a non-exhaustive-patterns error
-- See #1759

