{-# LANGUAGE TypeFamilies #-}

module Overlap13 where

import Prelude (fromInteger)

import Data.Int (Int)

type family F a b where
  F a a = Int
  F _ Int = Int
  F _ b = b

g :: a -> F a Int
g _ = (5 :: Int)




