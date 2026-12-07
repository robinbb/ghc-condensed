{-# LANGUAGE TypeFamilies #-}

module T18875 where

import Data.Maybe (Maybe(Just))
import Prelude (type (~))
import Prelude (error)

-- This exercises Note [Type equality cycles] in GHC.Tc.Solver.Equality

type family G a b where
  G (Maybe c) d = d

h :: (e ~ Maybe (G e f)) => e -> f
h (Just x) = x
h _ = error "h: unexpected argument"
