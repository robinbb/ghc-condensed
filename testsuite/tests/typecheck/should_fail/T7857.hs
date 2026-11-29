module T7857 where

import Data.Function (($))
import Prelude (undefined)

import Text.Printf

f :: a -> b
f = undefined

g i = f $ printf "" i
