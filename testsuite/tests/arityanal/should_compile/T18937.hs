{-# OPTIONS_GHC -O2 -fforce-recomp #-}

module T18937 where

import Prelude (fromInteger)

import Data.List (sum)
import Data.Function (id)
import Data.Int (Int)
import Prelude (Num((+)))

f :: [Int] -> Int -> Int
f []     = id
f (x:xs) = let y = sum [0..x]
           in \z -> f xs (y + z)
