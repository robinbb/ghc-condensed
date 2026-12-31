module Noinline01 where
import Prelude
import GHC.Magic

{-# INLINE f #-}
f _ = True

g = noinline f False
