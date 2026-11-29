
module ShouldCompile where

import Data.Bool (Bool(True))
import Data.Function (id)

f v = (\ (x :: forall a. a->a) -> True) id -- 'c'
