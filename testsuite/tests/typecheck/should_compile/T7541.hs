{-# OPTIONS_GHC -Wno-redundant-constraints #-}

module Test where

import Prelude

type Constrained x y r = (Eq x, Eq y) => x -> y -> r

f :: Constrained String String ()
-- Weird test case: (Eq String, Eq String) is simplifiable
f = undefined
