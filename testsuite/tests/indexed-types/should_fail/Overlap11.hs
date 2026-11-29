{-# LANGUAGE TypeFamilies #-}

module Overlap11 where

import Data.Int (Int)

type family F a b where
  F a a = Int
  F a b = b

g :: a -> F a Int
g x = (5 :: Int)




