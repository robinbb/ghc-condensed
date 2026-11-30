{-# language UnboxedTuples, UnboxedSums, MagicHash #-}

module TupleSumFamilies where

import Prelude (fromInteger)

import Data.Bool (Bool)
import Control.Monad (Monad)
import Control.Applicative (Applicative(pure))
import Data.Eq (Eq((==)))
import Data.Int (Int)
import System.IO (IO)
import Prelude (Double)

import Data.Tuple.Experimental
import Data.Sum.Experimental

b2 :: Int
b2 =
  case (5, 6) :: Tuple '(Int, Double) of
    (_, _) -> 5

ut :: Int
ut =
  case (# 5, 6 #) :: Tuple# '(Int, Double) of
    (# _, _ #) -> 5

us :: Int
us =
  case (# 5 | #) :: Sum# '(Int, Double) of
    (# a | #) -> a

c :: Constraints '(Monad m, Eq a) => a -> m Bool
c a = pure (a == a)

c1 :: Monad m => Eq a => a -> m Bool
c1 = c

c2 :: IO Bool
c2 = c1 (5 :: Int)
