{-# LANGUAGE NoFieldSelectors #-}

module T19843g where

import Prelude

data A = A {mop :: ()}
data Mup = Mup

foo = foo {mup = 1}
