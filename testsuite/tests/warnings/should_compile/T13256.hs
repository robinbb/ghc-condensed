module T13256 where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.Int (Int)

v :: Int
v = (\x -> case (x :: Int) of 100000000000000000000000000000000 -> 0) 8 :: Int
