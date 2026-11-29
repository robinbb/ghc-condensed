module B where

import Data.Bool (Bool)
import Data.Function (id)
import Data.Int (Int)

import F

f :: F Int -> Bool
f = id
