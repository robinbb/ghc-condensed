
module ShouldCompile where

import Prelude

type family T a

f :: a -> T a -> Int
f _ x = x `seq` 3
