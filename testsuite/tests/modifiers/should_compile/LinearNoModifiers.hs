{-# LANGUAGE LinearTypes, NoModifiers #-}

module LinearNoModifiers where

import Prelude (undefined)

import GHC.Types (Multiplicity)

f :: a %m -> b
f = undefined

data D m = D { d %m :: () }

g :: forall (m :: Multiplicity) . () %m -> ()
g x = let %m a = x in a
