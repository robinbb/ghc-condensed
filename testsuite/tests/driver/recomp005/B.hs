module B where

import Prelude

g :: Int -> Int
g x = x * 2
{-# NOINLINE [1] g #-}
