{-# LANGUAGE UnboxedTuples #-}

-- !!! Check that unboxed tuples can be function arguments
module Main where

import Prelude

data Ex = Ex (# Int,Int #)

{-# NOINLINE f #-} -- Make it harder to get right
f :: (# Int,Int #) -> Int
f _ = error "urk"

{-# NOINLINE g #-} -- Make it harder to get right
g (Ex (# x,_ #)) = x


main = print $ g (Ex (# 10, f (# 20, 30 #) #))