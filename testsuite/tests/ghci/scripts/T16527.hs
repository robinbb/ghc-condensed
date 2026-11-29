{-# LANGUAGE GADTs #-}
module T16527 where

import Data.Maybe (Maybe)
import Data.Int (Int)

data T where
  MkT1 :: (Int -> Int) -> T
  MkT2 :: (forall a. Maybe a) -> T
