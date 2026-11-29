module T6091 where

import Data.Int (Int)
import Prelude (Num((*)))

infixr 4 `foo`
foo :: Int -> Int -> Int
foo x y = x * y
