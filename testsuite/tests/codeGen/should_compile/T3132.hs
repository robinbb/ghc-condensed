module Spring where

import Prelude (fromInteger)

import Data.Int (Int)
import Prelude (Double, Num((+)))

import Data.Array.Unboxed

step :: UArray Int Double -> [Double]
step y = [y!1 + y!0]
