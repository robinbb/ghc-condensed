module ShouldSucceed where

import Prelude

g ((x:_),_) = x
g (_,_) = 2
