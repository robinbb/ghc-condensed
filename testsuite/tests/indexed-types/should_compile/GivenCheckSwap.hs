{-# LANGUAGE TypeFamilies #-}

module GivenCheckSwapMain where

import Data.Bool (Bool(False), otherwise)
import Data.Char (Char)
import Prelude (undefined, type (~))

type family S x

f :: a -> S a
f = undefined

g :: Char ~ S a => a -> Char
g y   | False           = f y
      | otherwise       = 'a'
