module T22997 where

import Prelude

{-# OPAQUE trivial #-}
trivial :: Int -> Int
trivial = succ

{-# OPAQUE pap #-}
pap :: Integer -> Integer
pap = (42 +)
