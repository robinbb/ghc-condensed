module T13170 where
import Data.Bool (Bool, (||))
import Data.Eq (Eq((==)))
import Data.Int (Int)
f :: Int -> Bool
f x = y == 2 || y == 3
  where y = -x
