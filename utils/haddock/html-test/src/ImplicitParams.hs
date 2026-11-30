{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE ImplicitParams #-}
module ImplicitParams where

import GHC.Records (getField)

import Prelude

data X = X

c :: (?x :: X) => X
c = ?x

d :: (?x :: X, ?y :: X) => (X, X)
d = (?x, ?y)

f :: ((?x :: X) => a) -> a
f a = let ?x = X in a
