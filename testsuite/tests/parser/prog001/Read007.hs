module ShouldCompile where

import Prelude

import Read006

myLength :: MyList a -> Int
myLength Empty = 0
myLength (_ ::: xs) = 1 + myLength xs

