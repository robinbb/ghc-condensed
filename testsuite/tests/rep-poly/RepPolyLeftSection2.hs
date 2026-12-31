{-# LANGUAGE MagicHash #-}

module RepPolyLeftSection2 where

import Prelude

import GHC.Exts

f :: forall r (a :: TYPE r). a -> a -> a
f = undefined

test1 :: forall r (a :: TYPE r). a -> a
test1 = ( undefined `f` )

