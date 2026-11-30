module Foo where

import Prelude (fromInteger)

import Data.Bool (Bool(False, True))
import Data.Ord (Ord((>)))
import Data.Int (Int)

type T a = Int

f :: T a -> Bool -> [Int]
f x b = case b of
               True  -> f x b
               False -> x : f x (x > 19)
