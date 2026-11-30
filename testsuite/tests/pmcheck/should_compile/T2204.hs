{-# OPTIONS_GHC -fwarn-incomplete-patterns -fwarn-overlapping-patterns #-}

module T2204 where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.Int (Int)
import Data.String (String)

f :: String -> Int
f "01" = 0

g :: Int -> Int
g 0 = 0
