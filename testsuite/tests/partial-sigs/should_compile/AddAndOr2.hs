{-# LANGUAGE PartialTypeSignatures #-}
module AddAndOr2 where

import Data.Bool ((||))
import Data.Int (Int)
import Prelude (Num((+)))

addAndOr2 :: _ -> _
addAndOr2 (a, b) (c, d) = (a `plus` d, b || c)
  where plus :: Int -> Int -> Int
        x `plus` y = x + y
