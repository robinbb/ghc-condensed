module ShouldCompile where

import Prelude (fromInteger)

import Data.Int (Int)
import Prelude (Num((+)))

import Read006

myLength :: MyList a -> Int
myLength Empty = 0
myLength (x ::: xs) = 1 + myLength xs

