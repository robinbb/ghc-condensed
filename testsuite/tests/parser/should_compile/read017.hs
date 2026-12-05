-- !!! Checking that empty declarations are permitted.
module ShouldCompile where


import Prelude (fromInteger)

import Data.Int (Int)

class Foo a where

class Foz a

x = 2 where 
y = 3

instance Foo Int where

f = f where _g = _g where
type T = Int
