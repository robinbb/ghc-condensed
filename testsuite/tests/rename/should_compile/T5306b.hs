{-# LANGUAGE TypeFamilies #-}
module T5306b where

import Data.Int (Int)

data family F a
data instance F Int = FInt
