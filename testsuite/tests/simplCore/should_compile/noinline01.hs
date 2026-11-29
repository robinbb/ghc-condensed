module Noinline01 where
import Data.Bool (Bool(False, True))
import GHC.Magic

{-# INLINE f #-}
f x = True

g = noinline f False
