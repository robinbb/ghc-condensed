-- !!! Expressions as patterns inside do stmt blocks
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: Int -> IO Int
f x = do
  (2+2) <- 2
  return x

