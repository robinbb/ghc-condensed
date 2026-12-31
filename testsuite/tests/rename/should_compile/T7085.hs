
module ShouldFail where

import Prelude

foo :: Int -> Int
foo n = n + 1
   where
     Nothing = Just n
