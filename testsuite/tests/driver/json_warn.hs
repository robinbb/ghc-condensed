module Foo where

import Prelude (fromInteger)

import Data.List (head)
import Data.Int (Int)

f :: Int -> Int
f x = 5

g :: [a] -> a
g = head
