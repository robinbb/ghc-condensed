{-# LANGUAGE MagicHash #-}

module RepPolyLeftSection2 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Prelude (undefined)

import GHC.Exts

f :: forall r (a :: TYPE r). a -> a -> a
f = undefined

test1 :: forall r (a :: TYPE r). a -> a
test1 = ( undefined `f` )

