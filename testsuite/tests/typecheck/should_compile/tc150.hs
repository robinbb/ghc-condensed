
module ShouldCompile where

import Data.Bool (Bool(True))
import Data.Function (id)

f _ = (\ (_ :: forall a. a->a) -> True) id -- 'c'
