{-# LANGUAGE Haskell2010 #-}
module T12563 where

import Prelude (undefined)

foo :: ((forall a. f a) -> f r) -> f r
foo g = undefined

x = \g -> foo g
