module RecompCompletePragmaB where

import Prelude (fromInteger)

import Data.Bool (Bool(True))
import Data.Int (Int)

import RecompCompletePragmaA

-- Use the pattern from A
usePattern :: Int -> Bool
usePattern = \P -> True

usePattern2 :: Bool -> Int
usePattern2 = \Q -> 0
