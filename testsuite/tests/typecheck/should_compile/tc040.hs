module ShouldSucceed where

import Data.Eq (Eq((==)))

-- !!! tests the deduction of contexts.

f :: (Eq a) => a -> [a]

f x = g x
      where
      g y = if (y == x) then [] else [y]
