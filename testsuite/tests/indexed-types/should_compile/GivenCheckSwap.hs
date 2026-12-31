
module GivenCheckSwapMain where

import Prelude

type family S x

f :: a -> S a
f = undefined

g :: Char ~ S a => a -> Char
g y   | False           = f y
      | otherwise       = 'a'
