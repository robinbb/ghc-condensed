module M (f) where

import Prelude (fromInteger)

import Data.Bool (otherwise)
import Data.Eq (Eq((==)))
import Data.Int (Int)
import Prelude (undefined)

f :: Int -> Int
f i = go [ 1, 0 ]
    where
      go :: [Int] -> Int
      go []     = undefined
      go [1]    = undefined
      go (x:xs) | x == i    = 2
                | otherwise = go xs
