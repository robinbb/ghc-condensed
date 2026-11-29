{-# LANGUAGE GADTs, ExistentialQuantification #-}

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T = forall a. T a (a->Int)

f ~(T x f) = f x
