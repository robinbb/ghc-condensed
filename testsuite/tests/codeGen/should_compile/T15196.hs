module M where

import Data.Bool (Bool(False, True))
import Data.Ord (Ord((<)))
import Prelude (Double)

f :: Double -> Double -> Bool
f x y = if x < y then True else False
