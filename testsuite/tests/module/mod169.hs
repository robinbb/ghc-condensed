-- !!! Non-clashing local binding and occurrence.
module M where

import Prelude (fromInteger)

import Data.Int (Int)

m :: Int
m = let length _ = 5 in length []
