module T13170 where
import Prelude
f :: Int -> Bool
f x = y == 2 || y == 3
  where y = -x
