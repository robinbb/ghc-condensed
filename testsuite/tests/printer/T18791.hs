{-# LANGUAGE GADTs #-}
module T18791 where

import Data.Int (Int)

data T where
  MkT :: Int -> T
