-- !!! Non-clashing local binding and occurrence.
module M where

import Prelude hiding (length)

m :: Int
m = let length _ = 5 in length []
