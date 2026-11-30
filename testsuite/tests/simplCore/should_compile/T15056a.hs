module T15056a where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.List (foldr)
import Data.Bool (Bool(True), otherwise, (&&))
import Data.Foldable (Foldable)
import Data.Int (Int)
import Prelude (Num((+), (-)))

test :: Int -> Bool
test 0 = True
test n = test (n-1)

foo :: Foldable t => Int -> t Int -> Int
foo n xs | test n && test (n+1)
         = foldr (+) n xs
         | otherwise
         = n+7
