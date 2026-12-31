
module GivenCheckDecomp where

import Prelude

type family S x

f :: a -> S a
f = undefined

g :: [S a] ~ [Char] => a -> Char
g y   | 'a' == 'b'      = f y
g _ = error "g: unexpected argument"
