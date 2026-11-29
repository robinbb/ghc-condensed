{-# LANGUAGE LinearTypes #-}
{-# LANGUAGE ImpredicativeTypes #-}

module T25185 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: Int -> Int
f x = x

g :: Int %1 -> Int
g y = f y
