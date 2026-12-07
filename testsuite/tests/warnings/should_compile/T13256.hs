module T13256 where

import Data.Eq ((==))
import Prelude (fromInteger)
import Prelude (error)

import Data.Int (Int)

v :: Int
v = (\x -> case (x :: Int) of 100000000000000000000000000000000 -> 0; _ -> error "v: unexpected value") 8 :: Int
