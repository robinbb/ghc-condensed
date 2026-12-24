{-# LANGUAGE ConstraintKinds #-}

module T11466 where

import Prelude  -- prelude-imports: no dump; list the names by hand
import GHC.Stack (HasCallStack)

-- This should be ok
type Bla = HasCallStack

-- This should be ook
f :: Bla => Int -> Int
f y = y

data T = T

-- But this should be rejected
instance Bla => Eq T

