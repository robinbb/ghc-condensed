{-# LANGUAGE PartialTypeSignatures #-}
module AddAndOr6 where

import Data.Bool (Bool, (||))
import Data.Int (Int)
import Prelude (Num((+)))

addAndOr6 :: (Int, _) -> (Bool, _) -> (_ Int Bool)
addAndOr6 (a, b) (c, d) = (a `plus` d, b || c)
  where plus :: Int -> Int -> Int
        x `plus` y = x + y
