module T19246a where

import Data.List (maximum, reverse)
import Data.Function (($), (.))
import Data.Ord (Ord)

f :: Ord a => [a] -> ([a], a)
{-# INLINABLE f #-}
f xs = (ys, maximum ys)
  where
    ys = reverse . reverse . reverse . reverse . reverse . reverse $ xs

