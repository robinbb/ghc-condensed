
module ShouldCompile where

import Prelude

data T a where
  T :: b -> (b->Int) -> a -> T a

f (T _ _ a) = a

