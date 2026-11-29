{-# LANGUAGE LinearTypes, GHC2021 #-}
module T18888 where

import Prelude (undefined)

f :: a %001 -> b
f x = undefined x
