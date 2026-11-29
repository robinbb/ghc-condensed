{-# LANGUAGE PartialTypeSignatures #-}
module AddAndOr5 where

import Data.Bool ((||))
import Data.Int (Int)
import Prelude (Num((+)))

addAndOr5 :: (_, _) -> (_, _) -> (_, _)
addAndOr5 (a, b) (c, d) = (a `plus` d, b || c)
  where plus :: Int -> Int -> Int
        x `plus` y = x + y
