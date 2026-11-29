{-# LANGUAGE LinearTypes #-}
module T18731 where

import Prelude (undefined)

f :: a %1 -> b
f x = undefined x
