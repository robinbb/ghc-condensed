{-# LANGUAGE Haskell2010 #-}

module T19977a where

import Prelude

-- See Note [Inferring principal types] in Ghc.Tc.Solver

f x = show [x]

g :: Show [a] => a -> String
g x = f x
