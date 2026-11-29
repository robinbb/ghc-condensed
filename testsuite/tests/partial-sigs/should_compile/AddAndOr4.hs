{-# LANGUAGE PartialTypeSignatures #-}
module AddAndOr4 where

import Data.Bool ((||))
import Data.Int (Int)
import Prelude (Num((+)))

addAndOr4 :: (_ _ _) -> (_ _ _) -> (_ _ _)
addAndOr4 (a, b) (c, d) = (a `plus` d, b || c)
  where plus :: Int -> Int -> Int
        x `plus` y = x + y
