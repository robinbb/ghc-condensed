{-# OPTIONS_GHC -Wno-redundant-constraints -Wno-simplifiable-class-constraints #-}

module Test where

import Data.Eq (Eq)
import Data.String (String)
import Prelude (undefined)

type Constrained x y r = (Eq x, Eq y) => x -> y -> r

f :: Constrained String String ()
-- Weird test case: (Eq String, Eq String) is simplifiable
f = undefined
