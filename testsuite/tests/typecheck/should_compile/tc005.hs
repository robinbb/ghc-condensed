module ShouldSucceed where

import Prelude (fromInteger)

g ((x:_),_) = x
g (_,_) = 2
