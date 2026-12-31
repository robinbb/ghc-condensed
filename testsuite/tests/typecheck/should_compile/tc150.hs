
module ShouldCompile where

import Prelude

f _ = (\ (_ :: forall a. a->a) -> True) id -- 'c'
