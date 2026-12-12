{-# LANGUAGE Haskell2010 #-}
module T12563 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Prelude (undefined)

foo :: ((forall a. f a) -> f r) -> f r
foo _g = undefined

x = \g -> foo g
