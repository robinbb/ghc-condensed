module T7857 where

import Prelude

import Text.Printf

f :: a -> b
f = undefined

g i = f $ printf "" i
