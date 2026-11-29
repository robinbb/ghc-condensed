{-# LANGUAGE GADTs #-}

-- #289

module ShouldCompile where

import Data.Bool (Bool)
import Data.Int (Int)

class C a where
  f :: a -> Bool

data T a where
  MkT :: (C a) => a -> T a

tf1 :: T Int -> Bool
tf1 (MkT aa) = f aa

tf2 :: T a -> Bool
tf2 (MkT aa) = f aa
