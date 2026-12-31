{-# LANGUAGE Haskell2010 #-}
module T12563 where

import Prelude

foo :: ((forall a. f a) -> f r) -> f r
foo _g = undefined

x = \g -> foo g
