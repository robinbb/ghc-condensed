module HyperStrUse where

import Prelude (fromInteger)

import Data.Bool (Bool(False, True))
import Data.Int (Int)
import Text.Show (Show(show))
import Prelude (Num((+)), error)

f :: (Int, Int) -> Bool -> Int
f (x,_) True = error (show x)
f (x,_) False = x +1
