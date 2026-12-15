{-# LANGUAGE TypeFamilies #-}

module Overlap11 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Int (Int)

type family F a b where
  F a a = Int
  F _ b = b

g :: a -> F a Int
g _x = (5 :: Int)




