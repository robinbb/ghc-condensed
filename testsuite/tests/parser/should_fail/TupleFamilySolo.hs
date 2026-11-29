{-# language MagicHash, UnboxedTuples #-}

module TupleFamilySolo where

import Data.Int (Int)

import Data.Tuple.Experimental (Tuple#)

unboxedSoloFam :: Int
unboxedSoloFam =
  case (# 1 #) :: Tuple# Int of
    _ -> 0
