{-# LANGUAGE TypeFamilies #-}

module GivenCheckDecomp where

import Data.Char (Char)
import Data.Eq (Eq((==)))
import Prelude (undefined, type (~))
import Prelude (error)

type family S x

f :: a -> S a
f = undefined

g :: [S a] ~ [Char] => a -> Char
g y   | 'a' == 'b'      = f y
g _ = error "g: unexpected argument"
