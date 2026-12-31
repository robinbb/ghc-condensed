module T13256 where

import Prelude

v :: Int
v = (\x -> case (x :: Int) of 100000000000000000000000000000000 -> 0; _ -> error "v: unexpected value") 8 :: Int
